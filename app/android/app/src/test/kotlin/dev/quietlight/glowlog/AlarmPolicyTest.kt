package dev.quietlight.glowlog

import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId
import org.junit.Assert.*
import org.junit.Test

class AlarmPolicyTest {
    private val zone = ZoneId.of("America/New_York")
    private fun day(value: String) = LocalDate.parse(value).toEpochDay()
    private fun utc(value: String) = Instant.parse(value).toEpochMilli()

    @Test fun gapMovesToFirstUsableInstant() {
        assertEquals(utc("2026-03-08T07:00:00Z"), AlarmPolicy.local(day("2026-03-08"), 150, zone))
    }

    @Test fun overlapUsesFirstOffset() {
        assertEquals(utc("2026-11-01T05:30:00Z"), AlarmPolicy.local(day("2026-11-01"), 90, zone))
        assertEquals(utc("2026-11-02T06:30:00Z"), AlarmPolicy.local(day("2026-11-02"), 90, zone))
    }

    @Test fun localClockRemainsStableAcrossZoneChange() {
        val d = day("2026-06-01")
        val eastern = AlarmPolicy.local(d, 450, zone)
        val singapore = AlarmPolicy.local(d, 450, ZoneId.of("Asia/Singapore"))
        assertEquals(utc("2026-06-01T11:30:00Z"), eastern)
        assertEquals(utc("2026-05-31T23:30:00Z"), singapore)
        assertEquals(d, AlarmPolicy.day(singapore, ZoneId.of("Asia/Singapore")))
    }

    @Test fun quietIsHalfOpenAndDoesNotRollIntoTomorrow() {
        assertTrue(AlarmPolicy.quiet(1320, 1320, 420))
        assertTrue(AlarmPolicy.quiet(419, 1320, 420))
        assertFalse(AlarmPolicy.quiet(420, 1320, 420))
        assertTrue(AlarmPolicy.quiet(500, 500, 510))
        assertFalse(AlarmPolicy.quiet(510, 500, 510))
        val d = day("2026-03-08")
        assertNull(AlarmPolicy.whenAllowed(AlarmPolicy.local(d, 1350, zone), zone, 1320, 420))
        assertEquals(AlarmPolicy.local(d, 420, zone),
            AlarmPolicy.whenAllowed(AlarmPolicy.local(d, 20, zone), zone, 1320, 420))
    }

    @Test fun higherPrioritySlotsAndUnknownChargesReduceRemainingBudget() {
        assertTrue(AlarmPolicy.budgetAvailable(3, 2, 0))
        assertFalse(AlarmPolicy.budgetAvailable(3, 3, 0))
        assertFalse(AlarmPolicy.budgetAvailable(3, 2, 1))
        assertFalse(AlarmPolicy.budgetAvailable(1, 0, 1))
        assertFalse(AlarmPolicy.budgetAvailable(0, 0, 0))
    }

    @Test fun staleOrClaimedCallbacksCannotPost() {
        assertTrue(AlarmPolicy.stillCurrent("a", 1, "a", 1, "wanted", false))
        assertFalse(AlarmPolicy.stillCurrent("a", 1, "b", 1, "wanted", false))
        assertFalse(AlarmPolicy.stillCurrent("a", 1, "a", 2, "wanted", false))
        assertFalse(AlarmPolicy.stillCurrent("a", 1, "a", 1, "wanted", true))
        for (state in listOf("submitted", "cancelled", "missed", "unknown", "blocked")) {
            assertFalse(AlarmPolicy.stillCurrent("a", 1, "a", 1, state, false))
        }
    }

    @Test fun attemptsUseMasterBoundaries() {
        assertEquals("early", AlarmPolicy.bucket(-1))
        assertEquals("onTime", AlarmPolicy.bucket(0))
        assertEquals("onTime", AlarmPolicy.bucket(60_000))
        assertEquals("late", AlarmPolicy.bucket(60_001))
        assertEquals("late", AlarmPolicy.bucket(600_000))
        assertEquals("missed", AlarmPolicy.bucket(600_001))
        assertEquals(1_800_000L, AlarmPolicy.FOLLOW_UP)
    }

    @Test fun bootContinuityIsExplicit() {
        assertFalse(AlarmPolicy.sameBoot(-1, -1))
        assertFalse(AlarmPolicy.sameBoot(22, 23))
        assertTrue(AlarmPolicy.sameBoot(23, 23))
    }
}
