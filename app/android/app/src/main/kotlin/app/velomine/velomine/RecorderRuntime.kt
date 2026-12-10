package app.velomine.velomine

import android.os.Handler
import android.os.Looper

/** What the recording screen reads: the live state of the foreground service, or idle. */
object RecorderRuntime {
    @Volatile
    var isRunning: Boolean = false

    @Volatile
    var state: String = "idle"

    @Volatile
    var rideId: String? = null

    @Volatile
    var startedAt: Long? = null

    @Volatile
    var endedAt: Long? = null

    @Volatile
    var distanceM: Double = 0.0

    @Volatile
    var movingMs: Long = 0L

    @Volatile
    var speedMs: Double? = null

    @Volatile
    var accuracyM: Double? = null

    @Volatile
    var error: String? = null

    /// The route this activity was started from with "Ride this", or null.
    @Volatile
    var followedRouteId: String? = null

    /// The latest fix, for the live map. Null until the first fix of the ride.
    @Volatile
    var latitude: Double? = null

    @Volatile
    var longitude: Double? = null

    /// The pause is automatic because the speed stayed at zero.
    @Volatile
    var autoPaused: Boolean = false

    /// The strap this phone remembers, if any. The connection itself is owned by the recorder service.
    @Volatile
    var sensorName: String? = null

    /// "none", "paired" (remembered, not connected), "connecting", "connected", "off" (Bluetooth disabled) or "denied".
    @Volatile
    var sensorStatus: String = "none"

    @Volatile
    var heartRateBpm: Int? = null

    /// Velomine is not exempt from battery optimisation, so Android may stop the GPS with the screen off. Read by the
    /// activity each time it comes to the front.
    @Volatile
    var batteryRestricted: Boolean = false

    fun snapshot(): RecorderStateMessage {
        val start = startedAt
        val elapsed = if (start == null) {
            0.0
        } else {
            ((endedAt ?: System.currentTimeMillis()) - start).coerceAtLeast(0) / 1000.0
        }
        return RecorderStateMessage(
            state = state,
            rideId = rideId,
            startedAt = start,
            elapsedS = elapsed,
            movingS = movingMs / 1000.0,
            distanceM = distanceM,
            speedMs = speedMs,
            accuracyM = accuracyM,
            error = error,
            autoPaused = autoPaused,
            sensorName = sensorName,
            sensorStatus = sensorStatus,
            heartRateBpm = heartRateBpm?.toLong(),
            followedRouteId = followedRouteId,
            latitude = latitude,
            longitude = longitude,
            batteryRestricted = batteryRestricted,
        )
    }

    fun reset() {
        state = "idle"
        rideId = null
        startedAt = null
        endedAt = null
        distanceM = 0.0
        movingMs = 0L
        speedMs = null
        accuracyM = null
        error = null
        autoPaused = false
        heartRateBpm = null
        followedRouteId = null
        latitude = null
        longitude = null
        sensorStatus = if (sensorName == null) "none" else "paired"
    }
}

/** One event stream for the recording screen. The service calls [emit] after every sample and state change. */
object RecorderEvents : RecorderEventsStreamHandler() {
    private val main = Handler(Looper.getMainLooper())
    private var sink: PigeonEventSink<RecorderStateMessage>? = null

    override fun onListen(p0: Any?, sink: PigeonEventSink<RecorderStateMessage>) {
        this.sink = sink
        sink.success(RecorderRuntime.snapshot())
    }

    override fun onCancel(p0: Any?) {
        sink = null
    }

    fun emit() {
        main.post {
            sink?.success(RecorderRuntime.snapshot())
        }
    }
}
