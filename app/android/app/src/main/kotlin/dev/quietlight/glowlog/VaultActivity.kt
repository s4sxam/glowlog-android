package dev.quietlight.glowlog

import android.Manifest
import android.app.ActivityManager
import android.app.KeyguardManager
import android.content.Context
import android.content.Intent
import android.content.res.Configuration
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.graphics.drawable.RippleDrawable
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.os.UserManager
import android.text.InputFilter
import android.text.InputType
import android.view.Gravity
import android.view.MotionEvent
import android.view.View
import android.view.WindowManager
import android.view.inputmethod.EditorInfo
import android.view.inputmethod.InputMethodManager
import android.widget.Button
import android.widget.EditText
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import androidx.activity.OnBackPressedCallback
import androidx.activity.result.contract.ActivityResultContracts
import androidx.biometric.BiometricManager
import androidx.biometric.BiometricPrompt
import androidx.core.content.ContextCompat
import androidx.core.view.ViewCompat
import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsCompat
import androidx.fragment.app.FragmentActivity
import java.time.LocalDate
import java.util.concurrent.CancellationException

/** A dedicated window keeps all proofs, provider results, images and sensitive
 * accessibility nodes native. The host is only allowed to request a destination. */
class VaultActivity : FragmentActivity() {
    companion object {
        private var changes: Map<String, String> = emptyMap()
        fun intent(context: Context, action: String, week: String?, markers: Map<String, String>): Intent {
            changes = if (action == "week") emptyMap() else markers.toMap()
            return Intent(context, VaultActivity::class.java).putExtra("action", action).putExtra("week", week)
        }
        fun configured(context: Context) = VaultStore.configured(context)
    }

    private val main = Handler(Looper.getMainLooper())
    private val store by lazy { VaultStore(applicationContext) }
    private var proof: VaultProof? = null
    private var newPrimary: ByteArray? = null
    private var recovery: ByteArray? = null
    private var bio: VaultBiometric? = null
    private var prompt: BiometricPrompt? = null
    private var status: VaultStatus? = null
    private var workflow: PhotoWorkflow? = null
    private var passphrase = false
    private var attached = false
    private var ready = false
    private var atGate = false
    private var back: () -> Unit = { leave() }
    private lateinit var cover: FrameLayout
    private lateinit var column: LinearLayout
    private var route = "home"
    private var period: LocalDate? = null
    private var markerDates = emptyMap<String, String>()
    private var handoff: (() -> Unit)? = null
    private var transfer: PhotoTransfer? = null
    private var transferStarted = 0L
    private val session = VaultSession()
    private val lease get() = session.epoch
    private var lastTouch = 0L
    private val idleClose = Runnable { lock() }
    internal val dark get() = when (intent.getStringExtra("appearance")) {
        "dark" -> true
        "light" -> false
        else -> resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK == Configuration.UI_MODE_NIGHT_YES
    }
    internal val reduceMotion get() = intent.getBooleanExtra("reduce", false) ||
        !android.animation.ValueAnimator.areAnimatorsEnabled()
    internal fun tone(day: String, night: String) = Color.parseColor(if (dark) night else day)
    internal val bg get() = tone("#F6F8F5", "#101713")
    internal val ink get() = tone("#17251E", "#EDF5EF")
    internal val subtle get() = tone("#46594D", "#A9BCAF")
    internal val accent get() = tone("#246B50", "#9CD9B5")
    internal val danger get() = tone("#A12626", "#FFB4AB")
    internal val stage = Color.parseColor("#111311")
    internal fun dp(px: Int) = (px * resources.displayMetrics.density + 0.5f).toInt()

    private val picker = registerForActivityResult(ActivityResultContracts.StartActivityForResult()) { result ->
        val item = transfer
        val data = result.data
        transfer = null
        if (result.resultCode == RESULT_OK && data != null && item != null &&
            SystemClock.elapsedRealtime() - transferStarted in 0..60_000L) {
            handoff = {
                try {
                    val selected = item.selected(data)
                    authenticate("Confirm local file access", false) { p -> display(p, selected) }
                } catch (_: Exception) { problem("Choose local files on this device. Cloud and virtual documents are unavailable.") }
            }
        } else handoff = { enter("Selection canceled or expired.") }
        resumeIfSafe()
    }

    private val cameraPermission = registerForActivityResult(ActivityResultContracts.RequestPermission()) { allowed ->
        handoff = {
            if (allowed) { route = "capture"; enter("Camera access granted. Unlock to continue.") }
            else problem("Camera access is off. Change it under Android app permissions, or import a local photo.") {
                startActivity(Intent(android.provider.Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                    Uri.fromParts("package", packageName, null)))
            }
        }
        resumeIfSafe()
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        if (dark) setTheme(android.R.style.Theme_Material_NoActionBar)
        super.onCreate(null)
        window.setBackgroundDrawable(android.graphics.drawable.ColorDrawable(bg))
        if (Build.VERSION.SDK_INT >= 31) window.setHideOverlayWindows(true)
        if (Build.VERSION.SDK_INT >= 33) setRecentsScreenshotEnabled(false)
        WindowCompat.setDecorFitsSystemWindows(window, false)
        val bars = WindowCompat.getInsetsController(window, window.decorView)
        bars.isAppearanceLightStatusBars = !dark
        bars.isAppearanceLightNavigationBars = !dark
        cover = FrameLayout(this).apply {
            setBackgroundColor(bg)
            isSaveEnabled = false
            isSaveFromParentEnabled = false
            importantForAutofill = View.IMPORTANT_FOR_AUTOFILL_NO_EXCLUDE_DESCENDANTS
            if (Build.VERSION.SDK_INT >= 30) importantForContentCapture = View.IMPORTANT_FOR_CONTENT_CAPTURE_NO_EXCLUDE_DESCENDANTS
            filterTouchesWhenObscured = true
        }
        ViewCompat.setOnApplyWindowInsetsListener(cover) { view, insets ->
            val pad = insets.getInsets(WindowInsetsCompat.Type.systemBars() or
                WindowInsetsCompat.Type.ime() or WindowInsetsCompat.Type.displayCutout())
            view.setPadding(pad.left, pad.top, pad.right, pad.bottom)
            insets
        }
        setContentView(cover)
        route = intent.getStringExtra("action") ?: "home"
        if (route == "week") {
            period = runCatching { LocalDate.parse(intent.getStringExtra("week")) }.getOrNull()
            if (period == null || period!! > LocalDate.now()) { finish(); return }
        } else markerDates = changes
        changes = emptyMap()
        onBackPressedDispatcher.addCallback(this, object : OnBackPressedCallback(true) {
            override fun handleOnBackPressed() { back() }
        })
    }

    private fun foreground() = attached && hasWindowFocus() && !isFinishing && !isDestroyed &&
        !isInMultiWindowMode && !isInPictureInPictureMode &&
        window.attributes.flags and WindowManager.LayoutParams.FLAG_SECURE != 0 &&
        getSystemService(UserManager::class.java)?.isUserUnlocked == true &&
        getSystemService(KeyguardManager::class.java)?.isDeviceLocked == false

    override fun onResume() { super.onResume(); attached = true; resumeIfSafe() }
    override fun onPause() { attached = false; revoke(); super.onPause() }
    override fun onDestroy() { revoke(); super.onDestroy() }
    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        if (!::cover.isInitialized) return
        if (!hasFocus && bio == null) revoke() else if (hasFocus) resumeIfSafe()
    }

    override fun dispatchTouchEvent(event: MotionEvent): Boolean {
        if (event.flags and (MotionEvent.FLAG_WINDOW_IS_OBSCURED or 2) != 0) return true
        return super.dispatchTouchEvent(event)
    }

    override fun onUserInteraction() {
        super.onUserInteraction()
        if (session.active && SystemClock.elapsedRealtime() - lastTouch > 300) touch()
    }

    private fun touch(): Boolean {
        lastTouch = SystemClock.elapsedRealtime()
        val seconds = status?.idle ?: 0
        if (!session.touch(lastTouch, seconds)) { lock(); return false }
        main.removeCallbacks(idleClose)
        if (seconds > 0) main.postDelayed(idleClose, seconds * 1000L)
        return true
    }

    private fun resumeIfSafe() {
        if (!attached || !hasWindowFocus() || isFinishing) return
        if (!foreground()) {
            revoke()
            page("Vault unavailable", "Use a full, unlocked screen to open the Vault.")
            button("Close") { leave() }.setOnClickListener { leave() }
            return
        }
        session.activate()
        if (!valid(lease)) { lock(); return }
        if (bio != null) return
        val continueAfter = handoff
        if (continueAfter != null) {
            handoff = null
            ready = true
            continueAfter()
        } else if (!ready) {
            ready = true
            enter()
        }
    }

    private fun revoke() {
        session.revoke()
        ready = false
        if (::cover.isInitialized) {
            cover.removeAllViews()
            column = LinearLayout(this)
        }
        // Let pending worker responses run their stale-token disposal paths.
        main.removeCallbacks(idleClose)
        workflow?.close()
        workflow = null
        val old = bio
        val oldProof = proof
        val oldPrimary = newPrimary
        val oldRecovery = recovery
        bio = null
        prompt?.cancelAuthentication()
        prompt = null
        proof = null
        newPrimary = null
        recovering = false
        recovery = null
        // Revoke access immediately. Clear buffers on the serial lane so a
        // canceled credential write cannot race a mutation of its inputs.
        VaultLane.io.execute {
            old?.close()
            oldProof?.close()
            oldPrimary?.fill(0)
            oldRecovery?.fill(0)
        }
        back = { leave() }
    }

    internal fun leave() { revoke(); finish() }
    internal fun lock() {
        revoke()
        route = if (period == null) "home" else "week"
        resumeIfSafe()
    }

    internal fun requestCamera() {
        revoke()
        try { cameraPermission.launch(Manifest.permission.CAMERA) }
        catch (_: Exception) { problem("Camera permission is unavailable. Try importing a local image.") }
    }

    internal fun pick(item: PhotoTransfer) {
        val request = try { item.request(this) } catch (_: Exception) {
            problem("A trusted local file picker is unavailable on this device.")
            return
        }
        transfer = item
        transferStarted = SystemClock.elapsedRealtime()
        revoke()
        try { picker.launch(request) } catch (_: Exception) {
            transfer = null
            resumeIfSafe()
        }
    }

    private fun valid(token: Long) = session.valid(token, SystemClock.elapsedRealtime())
    internal fun current(token: Long) = valid(token) && foreground()
    internal fun token() = lease

    internal fun <T> work(
        hold: Boolean = true,
        onError: (Throwable) -> Unit = { fault(it) },
        operation: (live: () -> Unit) -> T,
        done: (T) -> Unit
    ) {
        if (!foreground()) { revoke(); return }
        if (hold) page("Just a moment", "Working on this device…") { lock() }
        val token = lease
        val live = { if (!valid(token)) throw CancellationException() }
        VaultLane.io.execute {
            val result = runCatching { live(); operation(live) }
            main.post {
                if (current(token)) result.fold(done, onError)
                else VaultLane.io.execute { discard(result.getOrNull()) }
            }
        }
    }

    /** Results rejected before display were never attached to a rendering surface. */
    private fun discard(value: Any?) {
        when (value) {
            is android.graphics.Bitmap -> value.recycle()
            is Pair<*, *> -> { discard(value.first); discard(value.second) }
            is AutoCloseable -> value.close()
        }
    }

    private fun fault(error: Throwable) {
        when (error) {
            is InvalidProof, is VaultWait -> {
                // A failed fresh proof must release any earlier open catalog too.
                revoke()
                if (foreground()) {
                    session.activate()
                    ready = true
                    enter(if (error is InvalidProof) "That doesn’t match. Try again." else "")
                }
            }
            is DeviceUnavailable -> problem("A hardware-backed key is unavailable. Use an existing recovery code if you have one. Routines and ratings remain available.")
            is OutOfMemoryError -> problem("There isn’t enough memory to complete this action. Close other apps and try again.")
            else -> problem("We couldn’t verify or finish this action. Check free space, then reopen the Vault to check what was saved.")
        }
    }

    internal fun problem(copy: String, settings: (() -> Unit)? = null) {
        revoke()
        if (!foreground()) return
        session.activate()
        ready = true
        page("Vault paused", copy)
        button("Try again", primary = true) { lock() }
        if (settings != null) button("Open settings", click = settings)
        button("Close") { leave() }
    }

    internal fun page(title: String, copy: String = "", cancel: () -> Unit = { leave() }) {
        session.advance()
        back = cancel
        getSystemService(InputMethodManager::class.java)?.hideSoftInputFromWindow(cover.windowToken, 0)
        cover.removeAllViews()
        val scroll = ScrollView(this).apply { isFillViewport = true; isSaveEnabled = false }
        val width = resources.displayMetrics.widthPixels
        val pad = maxOf(dp(20), (width - dp(544)) / 2)
        column = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(pad, dp(16), pad, dp(28))
            isSaveEnabled = false
        }
        scroll.addView(column)
        cover.addView(scroll)
        line("GLOWLOG    /    PRIVATE VAULT", 12, accent, true)
        val heading = line(title, 27, ink, true)
        ViewCompat.setAccessibilityHeading(heading, true)
        ViewCompat.setAccessibilityPaneTitle(column, title)
        if (copy.isNotEmpty()) line(copy)
    }

    internal fun <V : View> add(view: V, height: Int = -2, gap: Int = 12): V {
        view.isSaveEnabled = false
        column.addView(view, LinearLayout.LayoutParams(-1, height).apply { topMargin = dp(gap) })
        return view
    }

    internal fun line(value: String, size: Int = 16, color: Int = subtle, bold: Boolean = false) =
        add(TextView(this).apply {
            text = value
            textSize = size.toFloat()
            setTextColor(color)
            if (bold) typeface = Typeface.create("sans-serif-medium", Typeface.NORMAL)
            setLineSpacing(dp(3).toFloat(), 1f)
        })

    internal fun button(label: String, primary: Boolean = false, destructive: Boolean = false, click: () -> Unit): Button {
        val epoch = lease
        val tint = if (destructive) danger else accent
        return add(Button(this).apply {
            text = label
            isAllCaps = false
            textSize = 16f
            minHeight = dp(50)
            gravity = Gravity.CENTER
            setTextColor(if (primary) tone("#FFFFFF", "#102B20") else tint)
            setPadding(dp(16), dp(12), dp(16), dp(12))
            val shape = GradientDrawable().apply {
                cornerRadius = dp(16).toFloat()
                setColor(if (primary) tint else tone("#FFFFFF", "#19231D"))
                if (!primary) setStroke(dp(1), tone("#D5E0D7", "#2F4136"))
            }
            background = RippleDrawable(android.content.res.ColorStateList.valueOf(0x33000000), shape, null)
            filterTouchesWhenObscured = true
            setOnClickListener { if (current(epoch)) click() }
        })
    }

    internal fun field(label: String, max: Int, digits: Boolean = false, hidden: Boolean = true): EditText =
        add(object : EditText(this) {
            override fun onTextContextMenuItem(id: Int) = false
        }.apply {
            hint = label
            contentDescription = label
            isLongClickable = false
            isSaveEnabled = false
            setTextIsSelectable(false)
            setTextColor(ink)
            setHintTextColor(subtle)
            textSize = 17f
            minHeight = dp(56)
            inputType = when {
                digits -> InputType.TYPE_CLASS_NUMBER or InputType.TYPE_NUMBER_VARIATION_PASSWORD
                hidden -> InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_VARIATION_PASSWORD or InputType.TYPE_TEXT_FLAG_NO_SUGGESTIONS
                else -> InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_FLAG_NO_SUGGESTIONS
            }
            imeOptions = EditorInfo.IME_FLAG_NO_PERSONALIZED_LEARNING or EditorInfo.IME_FLAG_NO_EXTRACT_UI
            filters = arrayOf(InputFilter.LengthFilter(max))
            background = GradientDrawable().apply {
                setColor(tone("#FFFFFF", "#19231D"))
                setStroke(dp(1), tone("#6B7E72", "#7C9484"))
                cornerRadius = dp(12).toFloat()
            }
            setPadding(dp(14), dp(12), dp(14), dp(12))
        })

    // Another window takes focus and revokes this session. Expand help in place
    // without recreating the fields or reading any credential from them.
    private fun codeHelp(explanation: String) {
        lateinit var toggle: Button
        lateinit var answer: TextView
        toggle = button("Which code do I enter?") {
            val expand = answer.visibility != View.VISIBLE
            answer.visibility = if (expand) View.VISIBLE else View.GONE
            ViewCompat.setStateDescription(toggle, if (expand) "Expanded" else "Collapsed")
        }.apply {
            val icon = getDrawable(R.drawable.ic_vault_info)?.mutate()?.apply { setTint(accent) }
            setCompoundDrawablesRelativeWithIntrinsicBounds(icon, null, null, null)
            compoundDrawablePadding = dp(12)
            gravity = Gravity.START or Gravity.CENTER_VERTICAL
            ViewCompat.setStateDescription(this, "Collapsed")
        }
        answer = line(explanation, 16, ink).apply {
            visibility = View.GONE
            accessibilityLiveRegion = View.ACCESSIBILITY_LIVE_REGION_POLITE
            setPadding(dp(16), dp(12), dp(16), dp(12))
            background = GradientDrawable().apply {
                setColor(tone("#DCEEE3", "#1F3B2D"))
                cornerRadius = dp(12).toFloat()
            }
        }
    }

    private fun enter(note: String = "") {
        atGate = false
        work(operation = { store.status() }) { state ->
            status = state
            if (!touch()) return@work
            when {
                state == null && route == "wipeAll" -> confirmWipe(true)
                state == null && route in listOf("week", "wipePhotos") -> {
                    page("Your Vault is empty", "Set up a lock from the Vault tab before adding photos.")
                    button("Close") { leave() }
                }
                state == null -> choose()
                state.seconds > 0 -> waitFor(state.seconds)
                route == "wipeAll" || route == "wipePhotos" -> confirmWipe(route == "wipeAll")
                route == "settings" -> settings()
                else -> {
                    atGate = true
                    val message = if (period == null) "Unlock your Vault" else "Unlock photos for this week"
                    authenticate(message, bioAllowed = true, hint = note) { p -> display(p) }
                }
            }
        }
    }

    private fun waitFor(seconds: Long) {
        page("Try again soon", "Repeated attempts start a wait. Your photos stay in the Vault.")
        val label = line("", 20, ink, true)
        val end = SystemClock.elapsedRealtime() + seconds * 1000
        val epoch = lease
        fun update() {
            if (!current(epoch)) return
            val remaining = (end - SystemClock.elapsedRealtime() + 999) / 1000
            if (remaining <= 0) enter() else {
                label.text = "Try again in $remaining seconds"
                main.postDelayed({ update() }, 1000L)
            }
        }
        update()
        button("Close") { leave() }
    }

    private fun authenticate(title: String, bioAllowed: Boolean = false, recoveryMode: Boolean = false,
                             hint: String = "", next: (VaultProof) -> Unit) {
        val phrase = status?.passphrase == true
        val method = if (recoveryMode) "recovery code" else if (phrase) "passphrase" else "PIN"
        page(title, if (recoveryMode) "Enter all eight groups. After recovery, choose a new lock and recovery code." else
            "Enter your $method. Five failed attempts start a wait before trying again.")
        if (period != null) line("$period  –  ${period!!.plusDays(6)}", 15, accent)
        if (hint.isNotBlank()) line(hint, 16, danger)
        codeHelp(if (recoveryMode)
            "Use the latest recovery code you saved for this Vault. Enter all eight groups in order, with four characters in each. The code uses digits 0–9 and letters A–F."
        else "Use the $method you chose for this Vault. Your phone lock and recovery code are separate.")
        val entry = field("Your $method", if (recoveryMode) 48 else if (phrase) 256 else 12, !phrase && !recoveryMode)
        val warn = line("", 14, danger)
        button(if (recoveryMode) "Recover" else if (atGate) "Unlock" else "Confirm", primary = true) {
            val text = entry.text.toString()
            val code = when {
                recoveryMode -> VaultCrypto.decodeCode(text)
                phrase -> VaultCrypto.phrase(text)
                else -> text.takeIf { it.matches(Regex("[0-9]{6,12}")) }?.toByteArray()
            }
            entry.text.clear()
            if (code == null) {
                warn.text = if (recoveryMode) "Enter eight groups of four characters." else "Check your $method."
            } else {
                work(operation = { live ->
                    try { store.prove(code, recoveryMode, live) } finally { code.fill(0) }
                }) { p -> proof = p; next(p) }
            }
        }
        if (bioAllowed && status?.bio == true && canBio()) button("Use biometrics") { biometric(null) }
        if (!recoveryMode) button("Use recovery code") {
            authenticate("Recover your Vault", recoveryMode = true) {
                recovering = true
                workflow?.close()
                workflow = null
                choose()
            }
        }
        button("Cancel") { leave() }
    }

    private fun choose(phrase: Boolean = false) {
        passphrase = phrase
        val name = if (phrase) "passphrase" else "PIN"
        page("Choose a $name", if (phrase) "Use 10–128 characters and several unrelated words."
            else "Use 6–12 digits. Avoid repeated numbers and sequences.")
        codeHelp("Choose a $name just for your Vault. Enter it twice to confirm it. GlowLog provides a separate recovery code.")
        val a = field("New $name", if (phrase) 256 else 12, !phrase)
        val b = field("Repeat your $name", if (phrase) 256 else 12, !phrase)
        val error = line("", 15, danger)
        button("Continue", primary = true) {
            val input = a.text.toString()
            val encoded = if (phrase) VaultCrypto.phrase(input) else input.takeIf(VaultCrypto::pin)?.toByteArray()
            if (encoded == null) error.text = "Choose a stronger $name."
            else if (input != b.text.toString()) {
                encoded.fill(0)
                b.text.clear()
                error.text = "Those don’t match. Try the second one again."
            } else {
                a.text.clear()
                b.text.clear()
                newPrimary = encoded
                if (route == "change" && proof != null && !recovering) commitCredentials() else showCode()
            }
        }
        button(if (phrase) "Use a PIN" else "Use a passphrase") { choose(!phrase) }
        button("Cancel") { leave() }
    }

    private var recovering = false
    private fun showCode() {
        val secret = VaultCrypto.bytes(16)
        recovery = secret
        page("Write down your recovery code",
            "Keep it on paper away from this phone. It only works with the existing Vault on this device. It can’t restore photos after you uninstall GlowLog or wipe your data.")
        val code = VaultCrypto.encodeCode(secret).split(" ")
        for ((index, group) in code.withIndex()) line("Group ${index + 1}   $group", 18, ink, true).apply {
            typeface = Typeface.MONOSPACE
            gravity = Gravity.CENTER
            textDirection = View.TEXT_DIRECTION_LTR
        }
        line("Write down each group in order. You’ll only see this code once. You’ll need two groups to continue.")
        button("I’ve written it down", primary = true) {
            val first = VaultCrypto.random.nextInt(8)
            val second = (first + 1 + VaultCrypto.random.nextInt(7)) % 8
            page("Confirm your code", "Enter only the two requested groups from your recovery code.")
            codeHelp("Use the recovery code you just wrote down. Copy the four characters from group ${first + 1} into the first field and group ${second + 1} into the second. Leave out the group numbers. Your Vault PIN or passphrase is separate.")
            fun groupField(index: Int): EditText {
                val label = "Group ${index + 1}"
                val title = line(label, 16, ink, true)
                return field(label, 4).apply {
                    id = View.generateViewId()
                    title.labelFor = id
                    hint = "4 characters"
                    textDirection = View.TEXT_DIRECTION_LTR
                }
            }
            val one = groupField(first)
            val two = groupField(second)
            val warning = line("", 14, danger)
            button("Confirm code", primary = true) {
                val correct = one.text.toString().equals(code[first], true) && two.text.toString().equals(code[second], true)
                one.text.clear()
                two.text.clear()
                if (correct) commitCredentials() else warning.text = "That doesn’t match. Check your paper copy."
            }
            button("Cancel") { leave() }
        }
        button("Cancel") { leave() }
    }

    private fun commitCredentials() {
        val p = proof
        val pw = newPrimary
        val code = recovery
        val usePhrase = passphrase
        work(operation = { live ->
            try { store.credentials(p, pw, usePhrase, code, live) }
            finally { pw?.fill(0); code?.fill(0); p?.close() }
        }) {
            newPrimary = null
            recovering = false
            proof = null
            recovery = null
            if (route !in listOf("capture", "import", "week")) route = "home"
            enter("Your Vault lock is ready. Unlock to continue.")
        }
    }

    private fun canBio() = Build.VERSION.SDK_INT >= 30 && BiometricManager.from(this)
        .canAuthenticate(BiometricManager.Authenticators.BIOMETRIC_STRONG) == BiometricManager.BIOMETRIC_SUCCESS

    private fun biometric(p: VaultProof?) {
        work(onError = { problem("Biometric unlock is unavailable. Use your PIN or passphrase.") },
            operation = { store.prepareBio(p) }) { op ->
            bio = op
            val epoch = lease
            val client = BiometricPrompt(this, ContextCompat.getMainExecutor(this), object : BiometricPrompt.AuthenticationCallback() {
                override fun onAuthenticationError(errorCode: Int, errString: CharSequence) {
                    if (bio === op) { bio = null; op.close(); lock() }
                }
                override fun onAuthenticationSucceeded(result: BiometricPrompt.AuthenticationResult) {
                    if (bio !== op) return
                    if (result.cryptoObject?.cipher !== op.cipher) { lock(); return }
                    fun complete() {
                        if (bio !== op) return
                        if (!current(epoch)) { lock(); return }
                        bio = null
                        work(operation = { live -> try { store.finishBio(op, live) } finally { op.close() } }) { key ->
                            if (key == null) lock() else display(key)
                        }
                    }
                    if (hasWindowFocus()) complete() else main.postDelayed({ complete() }, 300)
                }
            })
            prompt = client
            val info = BiometricPrompt.PromptInfo.Builder().setTitle(if (p == null) "Unlock your Vault" else "Enable biometric unlock")
                .setNegativeButtonText("Cancel").setAllowedAuthenticators(BiometricManager.Authenticators.BIOMETRIC_STRONG).build()
            try { client.authenticate(info, BiometricPrompt.CryptoObject(op.cipher)) }
            catch (_: Exception) { lock() }
        }
    }

    private fun settings() {
        page("Vault settings", "Leaving the Vault always locks it. Routines and ratings remain available without this lock.")
        button("Change PIN or passphrase") {
            authenticate("Confirm your current lock") { route = "change"; choose() }
        }
        button("Make a new recovery code") {
            authenticate("Replace recovery code") { showCode() }
        }
        if (status?.bio == true) button("Turn off biometric unlock") {
            authenticate("Disable biometric unlock") { changeSettings(it, null) }
        } else if (canBio()) button("Enable biometric unlock") {
            authenticate("Enable biometric unlock") { biometric(it) }
        } else line("Strong biometrics aren’t available on this device.")
        val timeout = status?.idle ?: 0
        line("Auto-lock when idle", 18, ink, true)
        for (seconds in listOf(0, 30, 60)) {
            val label = if (seconds == 0) "Off" else "$seconds seconds"
            button(if (timeout == seconds) "$label  ·  Selected" else label) {
                if (timeout != seconds) authenticate("Change auto-lock") { changeSettings(it, seconds) }
            }
        }
        button("Close") { leave() }
    }

    private fun changeSettings(p: VaultProof, idle: Int?) {
        work(operation = { live -> p.use { store.preferences(it, idle, live) } }) { leave() }
    }

    private fun confirmWipe(all: Boolean) {
        val title = if (all) "Wipe all data" else "Wipe photos only"
        page(title, if (all) "Permanently remove photos, notes, locks, routines, ratings, history, reminders and settings. GlowLog will close."
            else "Permanently remove all photos, thumbnails and photo notes. Your routines, ratings, history and Vault lock stay.")
        line("External copies and original imports stay where they are. This can’t be undone.", 16, danger)
        val word = field("Type WIPE to confirm", 4, hidden = false)
        val error = line("", 14, danger)
        button(title, destructive = true) {
            if (word.text.toString() != "WIPE") error.text = "Type WIPE in capital letters."
            else if (status == null && all) deviceOwnerReset()
            else authenticate(title) { p ->
                work(operation = { live ->
                    p.use {
                        if (all) {
                            live()
                            check(it.valid())
                            clearApp()
                        } else store.wipePhotos(it, live)
                    }
                }) { if (!all) { route = "home"; enter("Photos and photo notes removed. Your Vault lock stays.") } }
            }
        }
        button("Cancel") { leave() }
    }

    private fun clearApp() {
        runCatching { ReminderBridge.clearBlocking(applicationContext) }
        check(getSystemService(ActivityManager::class.java)?.clearApplicationUserData() == true)
    }

    private var resetStarted = 0L
    private val ownerPrompt = registerForActivityResult(ActivityResultContracts.StartActivityForResult()) { result ->
        if (result.resultCode == RESULT_OK && resetStarted != 0L &&
            SystemClock.elapsedRealtime() - resetStarted in 0..60_000L) {
            handoff = { work(operation = { live ->
                live()
                check(!configured(this))
                clearApp()
            }) { } }
        } else handoff = { leave() }
        resetStarted = 0L
        resumeIfSafe()
    }

    @Suppress("DEPRECATION")
    private fun deviceOwnerReset() {
        val request = getSystemService(KeyguardManager::class.java)
            ?.createConfirmDeviceCredentialIntent("Wipe all GlowLog data", "This permanently deletes your local history.")
        if (request == null) {
            problem("Set up a device lock first or use Android Settings to clear GlowLog storage.")
            return
        }
        revoke()
        resetStarted = SystemClock.elapsedRealtime()
        ownerPrompt.launch(request)
    }

    private fun display(p: VaultProof, selected: PhotoTransfer? = null) {
        val date = period
        work(operation = { p.use { store.open(it, date) } }) { catalog ->
            proof = null
            val flow = PhotoWorkflow(this, catalog, date, markerDates)
            workflow = flow
            when {
                selected != null -> flow.receive(selected)
                route == "capture" -> flow.startSet()
                route == "import" -> flow.importGuide()
                else -> flow.timeline()
            }
            atGate = false
        }
    }

    internal fun authorize(title: String, epoch: Long, then: (live: () -> Unit) -> Unit, done: () -> Unit) {
        authenticate(title) { p ->
            work(operation = { live ->
                p.use {
                    check(it.valid() && it.epoch == epoch)
                    then { live(); check(it.valid()) }
                }
            }) { proof = null; done() }
        }
    }
}
