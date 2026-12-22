package dev.quietlight.glowlog

/** Mutated on the UI thread, read from the serialized worker and UI threads.
 * Elapsed time is authoritative even while a handler callback is delayed. */
internal class VaultSession {
    @Volatile var epoch = 0L
        private set
    @Volatile var active = false
        private set
    @Volatile private var deadline = Long.MAX_VALUE

    fun activate() { active = true }
    fun advance() { epoch++ }
    fun revoke() {
        active = false
        advance()
        deadline = Long.MAX_VALUE
    }

    fun valid(token: Long, now: Long) = active && token == epoch && now < deadline

    fun touch(now: Long, idleSeconds: Int): Boolean {
        if (!valid(epoch, now)) return false
        deadline = if (idleSeconds > 0) now + idleSeconds * 1000L else Long.MAX_VALUE
        return true
    }
}
