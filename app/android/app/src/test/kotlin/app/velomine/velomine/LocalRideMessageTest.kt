package app.velomine.velomine

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertNull
import kotlin.test.assertTrue

class LocalRideMessageTest {
    @Test
    fun LocalRideMessage_ShouldBeImported_WhenTheSidecarSaysSo() {
        val ride = localRideMessage(mapOf("id" to "imported-ride", "startedAt" to 1_700_000_000_000L, "state" to "ready", "imported" to true))

        assertTrue(ride.imported)
    }

    @Test
    fun LocalRideMessage_ShouldTakeTheOldDefaults_WhenAnOlderSidecarLacksTheFields() {
        // A sidecar from before accounts, uploads and imports: only what the first recorder wrote. org.json gives
        // whole numbers as Int, so startedAt arrives as one too.
        val ride = localRideMessage(mapOf("id" to "old-ride", "startedAt" to 1_700_000, "distanceM" to 12))

        assertFalse(ride.imported)
        assertEquals(1_700_000L, ride.startedAt)
        assertEquals(12.0, ride.distanceM)
        assertEquals("interrupted", ride.state)
        assertEquals(0L, ride.uploadAttempts)
        assertNull(ride.accountId)
    }
}
