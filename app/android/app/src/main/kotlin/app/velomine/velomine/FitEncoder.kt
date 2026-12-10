package app.velomine.velomine

import com.garmin.fit.Activity
import com.garmin.fit.ActivityMesg
import com.garmin.fit.BufferEncoder
import com.garmin.fit.DateTime
import com.garmin.fit.Event
import com.garmin.fit.EventMesg
import com.garmin.fit.EventType
import com.garmin.fit.File
import com.garmin.fit.FileIdMesg
import com.garmin.fit.Fit
import com.garmin.fit.Manufacturer
import com.garmin.fit.RecordMesg
import com.garmin.fit.SessionMesg
import com.garmin.fit.Sport
import com.garmin.fit.SubSport
import com.garmin.fit.TimerTrigger
import kotlin.math.roundToLong

/**
 * Writes a phone ride as a FIT activity with Garmin's FIT SDK, the same one the server reads it with: file id, timer
 * events, records, one session and one activity.
 *
 * No speed or distance fields: the server works both out from the positions, so the ride's speed source is recorded
 * as GPS, which is what it is. Power and cadence come with later recorder slices.
 */
object FitEncoder {
    fun encode(ride: RawRide): ByteArray {
        require(ride.samples.size >= 2) { "A FIT ride needs at least two samples." }

        // Protocol 1.0: no developer fields are written, and every FIT reader accepts it.
        val encoder = BufferEncoder(Fit.ProtocolVersion.V1_0)
        encoder.write(
            FileIdMesg().apply {
                type = File.ACTIVITY
                manufacturer = Manufacturer.DEVELOPMENT
                product = 1
                serialNumber = 1L
                timeCreated = fitTime(ride.startMs)
            },
        )

        for (item in normalizedEvents(ride)) {
            encoder.write(
                EventMesg().apply {
                    timestamp = fitTime(item.timeMs)
                    event = Event.TIMER
                    eventType = eventType(item.kind)
                    eventGroup = 0
                    timerTrigger = TimerTrigger.MANUAL
                },
            )
        }

        for (sample in ride.samples) {
            encoder.write(
                RecordMesg().apply {
                    timestamp = fitTime(sample.timeMs)
                    positionLat = semicircles(sample.latitude)
                    positionLong = semicircles(sample.longitude)
                    // The field holds -500 m to 12606 m (scale 5, offset 500).
                    altitude = sample.altitude?.takeUnless { it.isNaN() }?.coerceIn(-500.0, 12_606.0)?.toFloat()
                    heartRate = sample.heartRate?.coerceIn(1, 254)?.toShort()
                },
            )
        }

        encoder.write(
            SessionMesg().apply {
                timestamp = fitTime(ride.endMs)
                startTime = fitTime(ride.startMs)
                sport = if (ride.ebike) Sport.E_BIKING else Sport.CYCLING
                subSport = subSport(ride.rideType)
                totalElapsedTime = ride.elapsedMs / 1000f
                totalTimerTime = ride.movingMs / 1000f
            },
        )

        encoder.write(
            ActivityMesg().apply {
                timestamp = fitTime(ride.endMs)
                numSessions = 1
                type = Activity.MANUAL
                localTimestamp = fitSeconds(ride.endMs) + ride.offsetMinutes.toLong() * 60
            },
        )

        return encoder.close()
    }

    /** The FIT sub-sport for the type chosen on the phone. */
    private fun subSport(rideType: String): SubSport = when (rideType) {
        "gravel" -> SubSport.GRAVEL_CYCLING
        "mountain" -> SubSport.MOUNTAIN
        "track" -> SubSport.TRACK_CYCLING
        "indoor" -> SubSport.INDOOR_CYCLING
        "virtual" -> SubSport.VIRTUAL_ACTIVITY
        "commute" -> SubSport.COMMUTING
        else -> SubSport.ROAD
    }

    private fun normalizedEvents(ride: RawRide): List<RawEvent> {
        val events = ride.events.toMutableList()
        if (events.none { it.kind == "start" }) {
            events += RawEvent("start", ride.startMs)
        }
        if (events.none { it.kind == "stop" }) {
            events += RawEvent("stop", ride.endMs)
        }
        return events.sortedBy { it.timeMs }
    }

    private fun eventType(kind: String): EventType = when (kind) {
        "pause" -> EventType.STOP
        "stop" -> EventType.STOP_ALL
        else -> EventType.START // start and resume
    }

    /** Whole seconds since the FIT epoch (1989-12-31), as the old files had them. */
    private fun fitSeconds(epochMillis: Long): Long = epochMillis / 1000 - DateTime.OFFSET / 1000

    private fun fitTime(epochMillis: Long) = DateTime(fitSeconds(epochMillis))

    private fun semicircles(degrees: Double?): Int? =
        degrees?.takeUnless { it.isNaN() }?.let { (it / 180.0 * 2_147_483_648.0).roundToLong().toInt() }
}
