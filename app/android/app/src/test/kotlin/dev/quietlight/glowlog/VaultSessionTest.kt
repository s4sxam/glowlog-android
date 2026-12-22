package dev.quietlight.glowlog

import org.junit.Assert.*
import org.junit.Test

class VaultSessionTest {
    @Test fun delayedTimerDoesNotAllowInteractionToReviveExpiredSession() {
        val session = VaultSession()
        session.activate()
        val token = session.epoch
        assertTrue(session.touch(100, 30))
        assertTrue(session.valid(token, 30_099))
        assertFalse(session.touch(30_100, 30))
        assertFalse(session.touch(30_101, 0))
        assertFalse(session.valid(token, 30_102))
    }

    @Test fun timelyInteractionExtendsDeadlineButPageAndLockRevokeOldCallbacks() {
        val session = VaultSession()
        session.activate()
        val original = session.epoch
        assertTrue(session.touch(0, 60))
        assertTrue(session.touch(59_000, 60))
        assertTrue(session.valid(original, 60_000))
        session.advance()
        val next = session.epoch
        assertFalse(session.valid(original, 60_100))
        assertTrue(session.valid(next, 60_100))
        session.revoke()
        assertFalse(session.valid(next, 60_101))
        assertFalse(session.touch(60_101, 0))
        session.activate()
        assertTrue(session.touch(65_000, 0))
        assertTrue(session.valid(session.epoch, 400_000))
        assertFalse(session.valid(next, 400_000))
    }
}
