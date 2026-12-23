package dev.quietlight.glowlog.smoke;

import android.app.Activity;
import android.app.Instrumentation;
import android.app.UiAutomation;
import android.content.Context;
import android.content.Intent;
import android.content.pm.ApplicationInfo;
import android.content.pm.PackageManager;
import android.os.Bundle;
import android.os.SystemClock;
import android.system.Os;
import android.system.OsConstants;
import android.view.WindowManager;
import android.view.accessibility.AccessibilityNodeInfo;
import java.io.DataInputStream;
import java.io.File;
import java.io.FileInputStream;
import java.nio.charset.StandardCharsets;
import java.security.KeyStore;
import java.util.Locale;

/** Separate, same-signer Android instrumentation. Never linked into the app.
 * Intended for a clean emulator with synthetic data only. No UI dumps, secrets,
 * user text or filesystem locations are returned to the command line. */
public final class ReleaseSmoke extends Instrumentation {
    private String stage = "startup";
    private String expected;

    @Override public void onCreate(Bundle args) {
        super.onCreate(args);
        expected = args != null && "return".equals(args.getString("mode"))
                ? "today" : "birth year";
        start();
    }

    private void require(boolean result) {
        if (!result) throw new AssertionError();
    }

    private boolean label(AccessibilityNodeInfo node, int depth) {
        if (node == null || depth > 50) return false;
        try {
            if (node.isVisibleToUser()) {
                for (CharSequence word : new CharSequence[]{node.getText(), node.getContentDescription()}) {
                    if (word != null && word.toString().toLowerCase(Locale.ROOT).contains(expected)) return true;
                }
            }
            for (int i = 0; i < node.getChildCount(); i++) {
                if (label(node.getChild(i), depth + 1)) return true;
            }
            return false;
        } finally {
            node.recycle();
        }
    }

    @Override public void onStart() {
        Bundle report = new Bundle();
        try {
            Context app = getTargetContext();
            String id = app.getPackageName();
            stage = "release-policy";
            require("dev.quietlight.glowlog.preview".equals(id));
            int flags = app.getApplicationInfo().flags;
            require((flags & (ApplicationInfo.FLAG_ALLOW_BACKUP | ApplicationInfo.FLAG_DEBUGGABLE)) == 0);
            require(app.checkSelfPermission("android.permission.INTERNET") == PackageManager.PERMISSION_GRANTED);
            require(!android.security.NetworkSecurityPolicy.getInstance().isCleartextTrafficPermitted());
            report.putLong("pageBytes", Os.sysconf(OsConstants._SC_PAGESIZE));
            stage = "launch";
            UiAutomation ui = getUiAutomation();
            Intent entry = app.getPackageManager().getLaunchIntentForPackage(id);
            require(entry != null);
            Activity host = startActivitySync(entry.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK));
            stage = "secure-window";
            runOnMainSync(() -> require((host.getWindow().getAttributes().flags &
                    WindowManager.LayoutParams.FLAG_SECURE) != 0));
            stage = "app-storage";
            File base = app.getNoBackupFilesDir();
            File journal = new File(base, "core/journal.db");
            long end = SystemClock.elapsedRealtime() + 180000;
            while (journal.length() < 512 && SystemClock.elapsedRealtime() < end) SystemClock.sleep(500);
            require(journal.length() >= 512 && new File(base,"core/slot").length() == 61);
            stage = "keystore";
            KeyStore keys = KeyStore.getInstance("AndroidKeyStore");
            keys.load(null);
            require(keys.containsAlias(id + ".core.v1"));
            stage = "encrypted-header";
            byte[] prefix = new byte[16];
            try (DataInputStream in = new DataInputStream(new FileInputStream(journal))) {
                in.readFully(prefix);
            }
            require(!new String(prefix, StandardCharsets.US_ASCII).startsWith("SQLite format 3"));
            stage = "reminder-storage";
            File delivery = new File(base, "delivery.db");
            while (delivery.length() == 0 && SystemClock.elapsedRealtime() < end) SystemClock.sleep(500);
            require(delivery.length() > 0);
            stage = "visible-route";
            boolean firstRun = "birth year".equals(expected);
            while (!label(ui.getRootInActiveWindow(), 0)) {
                if (firstRun) {
                    expected = "choose a theme";
                    if (label(ui.getRootInActiveWindow(), 0)) break;
                    expected = "birth year";
                }
                require(SystemClock.elapsedRealtime() < end);
                SystemClock.sleep(700);
            }
            report.putString("result", "PASS");
            finish(Activity.RESULT_OK, report);
        } catch (Throwable failure) {
            report.putString("result", "FAIL " + stage);
            finish(Activity.RESULT_CANCELED, report);
        }
    }
}
