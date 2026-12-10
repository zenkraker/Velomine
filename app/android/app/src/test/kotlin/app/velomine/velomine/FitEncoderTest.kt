package app.velomine.velomine

import com.garmin.fit.ActivityMesg
import com.garmin.fit.Decode
import com.garmin.fit.EventMesg
import com.garmin.fit.EventType
import com.garmin.fit.FileIdMesg
import com.garmin.fit.Manufacturer
import com.garmin.fit.Mesg
import com.garmin.fit.MesgNum
import com.garmin.fit.RecordMesg
import com.garmin.fit.SessionMesg
import com.garmin.fit.Sport
import com.garmin.fit.SubSport
import java.io.ByteArrayInputStream
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull
import kotlin.test.assertTrue

/**
 * Reads the bytes [FitEncoder] produced back with Garmin's decoder, the reader the server uses too, so this is the
 * check that a ride leaves the phone in a file the server accepts.
 */
class FitEncoderTest {
    private val startMs = 1_700_000_000_000L
    private val endMs = startMs + 60_000

    private fun ride(events: List<RawEvent> = emptyList(), ebike: Boolean = false, rideType: String = "road") = RawRide(
        startMs = startMs,
        endMs = endMs,
        offsetMinutes = 60,
        samples = listOf(
            sample(0, 46.0, 11.0, altitude = 250.0, heartRate = 120),
            sample(60_000, 46.001, 11.001, altitude = 252.0, heartRate = 130),
        ),
        events = events,
        rideType = rideType,
        ebike = ebike,
    )

    private fun sample(
        offsetMs: Long,
        latitude: Double?,
        longitude: Double?,
        altitude: Double?,
        heartRate: Int?,
    ) = RawSample(
        timeMs = startMs + offsetMs,
        latitude = latitude,
        longitude = longitude,
        altitude = altitude,
        speed = null,
        accuracy = 5.0,
        heartRate = heartRate,
    )

    @Test
    fun FitEncoder_ShouldWriteAFileThatPassesTheIntegrityCheck_WhenTheRideIsTwoSamples() {
        val fit = FitEncoder.encode(ride())

        assertTrue(Decode().checkFileIntegrity(ByteArrayInputStream(fit)))
        val fileId = FileIdMesg(messages(fit).single { it.num == MesgNum.FILE_ID })
        assertEquals(Manufacturer.DEVELOPMENT, fileId.manufacturer)
    }

    @Test
    fun FitEncoder_ShouldWriteBothSamples_WhenTheRideHasTwo() {
        val records = messages(FitEncoder.encode(ride())).filter { it.num == MesgNum.RECORD }.map(::RecordMesg)

        assertEquals(2, records.size)
        assertEquals(fitSeconds(startMs), records[0].timestamp.timestamp)
        assertEquals(semicircles(46.0), records[0].positionLat)
        assertEquals(semicircles(11.0), records[0].positionLong)
        // Altitude is stored in 1/5 m, so 250 m reads back exactly.
        assertEquals(250f, records[0].altitude)
        assertEquals(120.toShort(), records[0].heartRate)
        assertEquals(130.toShort(), records[1].heartRate)
    }

    @Test
    fun FitEncoder_ShouldLeavePositionOut_WhenTheSampleHasNone() {
        val withGap = ride().copy(
            samples = listOf(
                sample(0, null, null, altitude = null, heartRate = 110),
                sample(60_000, 46.001, 11.001, altitude = 252.0, heartRate = 130),
            ),
        )

        val first = messages(FitEncoder.encode(withGap)).first { it.num == MesgNum.RECORD }.let(::RecordMesg)

        assertNull(first.positionLat)
        assertNull(first.altitude)
        assertEquals(110.toShort(), first.heartRate)
    }

    @Test
    fun FitEncoder_ShouldWriteTheSessionAndActivity_WhenTheRideIsFinished() {
        val all = messages(FitEncoder.encode(ride()))
        val session = SessionMesg(all.single { it.num == MesgNum.SESSION })
        val activity = ActivityMesg(all.single { it.num == MesgNum.ACTIVITY })

        assertEquals(fitSeconds(startMs), session.startTime.timestamp)
        assertEquals(60f, session.totalElapsedTime)
        assertEquals(60f, session.totalTimerTime)
        assertEquals(Sport.CYCLING, session.sport)
        assertEquals(SubSport.ROAD, session.subSport)
        assertEquals(1, activity.numSessions)
        assertEquals(3600L, activity.localTimestamp - fitSeconds(endMs)) // the local timestamp carries the offset
    }

    @Test
    fun FitEncoder_ShouldWriteEBikingAndGravel_WhenTheRideIsAGravelEBike() {
        val session = SessionMesg(messages(FitEncoder.encode(ride(ebike = true, rideType = "gravel"))).single { it.num == MesgNum.SESSION })

        assertEquals(Sport.E_BIKING, session.sport)
        assertEquals(SubSport.GRAVEL_CYCLING, session.subSport)
    }

    @Test
    fun FitEncoder_ShouldWriteTimerStartAndStop_WhenTheRideHasNoEvents() {
        val events = messages(FitEncoder.encode(ride())).filter { it.num == MesgNum.EVENT }.map(::EventMesg)

        assertEquals(listOf(EventType.START, EventType.STOP_ALL), events.map { it.eventType })
    }

    @Test
    fun FitEncoder_ShouldWritePauseAsStopAndResumeAsStart_WhenTheRidePaused() {
        val paused = ride(
            events = listOf(
                RawEvent("start", startMs),
                RawEvent("pause", startMs + 20_000),
                RawEvent("resume", startMs + 30_000),
                RawEvent("stop", endMs),
            ),
        )

        val all = messages(FitEncoder.encode(paused))
        val events = all.filter { it.num == MesgNum.EVENT }.map(::EventMesg)
        val session = SessionMesg(all.single { it.num == MesgNum.SESSION })

        assertEquals(listOf(EventType.START, EventType.STOP, EventType.START, EventType.STOP_ALL), events.map { it.eventType })
        // 60 s elapsed, minus the 10 s paused between 20 s and 30 s.
        assertEquals(50f, session.totalTimerTime)
    }

    private fun messages(fit: ByteArray): List<Mesg> {
        val result = mutableListOf<Mesg>()
        assertTrue(Decode().read(ByteArrayInputStream(fit)) { result += it })
        return result
    }

    private fun fitSeconds(epochMillis: Long): Long = epochMillis / 1000 - 631_065_600L

    private fun semicircles(degrees: Double): Int = Math.round(degrees / 180.0 * 2_147_483_648.0).toInt()
}
