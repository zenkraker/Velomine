package app.velomine.velomine

import android.Manifest
import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.location.LocationManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.PowerManager
import android.provider.Settings
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import kotlinx.coroutines.CancellableContinuation
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.MainScope
import kotlinx.coroutines.NonCancellable
import kotlinx.coroutines.cancel
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.suspendCancellableCoroutine
import kotlinx.coroutines.withContext
import kotlin.coroutines.resume

class MainActivity : FlutterActivity() {
    private val scope = MainScope()
    private var permissionRequest: CancellableContinuation<Boolean>? = null
    private var sensorPermissionRequest: CancellableContinuation<Boolean>? = null
    private var sensorScanner: HeartRateScanner? = null
    private val sensorStore by lazy { SensorStore(applicationContext) }
    private var incomingEvents: IncomingEventsApi? = null
    private val debug: Boolean
        get() = (applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE) != 0

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        sensorStore.read()?.let {
            if (!RecorderRuntime.isRunning) {
                RecorderRuntime.sensorName = it.name
                RecorderRuntime.sensorStatus = "paired"
            }
        }
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        SecureStorageApi.setUp(messenger, SecureStorage(SecureTokenStore(applicationContext)))
        RecorderApi.setUp(messenger, Recorder(RideStore(applicationContext)))
        RecorderEventsStreamHandler.register(messenger, RecorderEvents)
        // What other apps send: Share, and Open with. The app asks for the result with `take`.
        IncomingApi.setUp(
            messenger,
            object : IncomingApi {
                override fun take() = IncomingFiles.take()
            },
        )
        incomingEvents = IncomingEventsApi(messenger)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // A recreated activity (rotation) still holds the intent it was started with; it was handled the first time.
        if (savedInstanceState == null) receiveFiles(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        receiveFiles(intent)
    }

    /** Copies the files of a Share or Open with into the app's storage, then tells the app they arrived. */
    private fun receiveFiles(intent: Intent?) {
        if (!IncomingIntent.isIncoming(intent)) return
        val uris = IncomingIntent.uris(intent)
        // Handled once: the same intent comes back after a restart of the activity.
        intent?.action = Intent.ACTION_MAIN
        // A share of text carries no file; there is nothing to say.
        if (uris.isEmpty()) return
        val importer = RideImporter(applicationContext.contentResolver, RideStore(applicationContext))
        scope.launch {
            // Recorded even when the activity closes meanwhile (a rotation): the next one takes it when it starts.
            withContext(Dispatchers.IO + NonCancellable) {
                val outcome = try {
                    importer.import(uris)
                } catch (e: Exception) {
                    log("receiving files failed: $e")
                    ImportOutcome(0, 0, emptyList())
                }
                IncomingFiles.record(outcome)
                log("received files: added=${outcome.added} alreadyHere=${outcome.alreadyHere} rejected=${outcome.rejected.size}")
            }
            try {
                incomingEvents?.arrived()
            } catch (e: FlutterError) {
                // The app is not listening yet; it takes what is waiting when it starts.
                log("could not tell the app that files arrived: ${e.code}")
            }
        }
    }

    private class SecureStorage(private val store: SecureTokenStore) : SecureStorageApi {
        override fun readRefreshToken(): String? = store.read()

        override fun writeRefreshToken(token: String): Boolean = store.write(token)

        override fun clear() = store.clear()
    }

    /** The recorder's foreground service and the rides it keeps. File work runs off the main thread. */
    private inner class Recorder(private val store: RideStore) : RecorderApi {
        override suspend fun requestPermissions(): Boolean = requestRecorderPermissions()

        override fun start(options: StartRideMessage) {
            log("recorder call start $options")
            recorderStartProblem()?.let {
                log("start refused: $it")
                throw FlutterError(it, "The recorder cannot start.")
            }
            startRecorderService(
                RecorderService.ACTION_START,
                foreground = true,
                autoPause = options.autoPause,
                rideType = options.rideType,
                ebike = options.ebike,
                accountId = options.accountId,
                followedRouteId = options.followedRouteId,
            )
        }

        override fun pause() = startRecorderService(RecorderService.ACTION_PAUSE, foreground = false)

        override fun resume() = startRecorderService(RecorderService.ACTION_RESUME, foreground = false)

        override fun stop() = startRecorderService(RecorderService.ACTION_STOP, foreground = false)

        override fun getState(): RecorderStateMessage = RecorderRuntime.snapshot()

        override suspend fun requestSensorPermissions(): Boolean = this@MainActivity.requestSensorPermissions()

        override suspend fun scanSensors(): List<SensorMessage> = this@MainActivity.scanSensors()

        override fun pairSensor(sensor: SensorMessage) {
            val address = sensor.address.takeIf { it.isNotBlank() }
                ?: throw FlutterError("bad_argument", "No strap was sent.")
            val name = sensor.name.takeIf { it.isNotBlank() } ?: address
            sensorStore.save(PairedSensor(address, name))
            RecorderRuntime.sensorName = name
            RecorderRuntime.sensorStatus = "paired"
            RecorderRuntime.heartRateBpm = null
            RecorderEvents.emit()
            log("paired strap $name at $address")
        }

        override fun forgetSensor() {
            sensorStore.clear()
            RecorderRuntime.sensorName = null
            RecorderRuntime.sensorStatus = "none"
            RecorderRuntime.heartRateBpm = null
            RecorderEvents.emit()
            log("forgot the paired strap")
        }

        override suspend fun listRides(accountId: String?): List<LocalRideMessage> =
            inBackground("listRides") { store.list(claimFor = accountId).map(::localRideMessage) }

        override suspend fun readFit(id: String): ByteArray? = inBackground("readFit") { store.readFit(id) }

        override suspend fun finalizeRide(id: String): LocalRideMessage =
            inBackground("finalizeRide") { localRideMessage(store.finalize(id)) }

        override suspend fun deleteRide(id: String): Boolean = inBackground("deleteRide") { store.delete(id) }

        override fun markUploadState(upload: UploadStateMessage) = store.markUpload(
            upload.id,
            upload.state,
            serverRideId = upload.serverRideId,
            error = upload.error,
            attempts = upload.attempts?.toInt(),
        )

        override fun scheduleUpload(serverUrl: String) {
            if (serverUrl.isNotBlank()) RideUploadScheduler.schedule(applicationContext, serverUrl)
        }

        override fun openBatterySettings() {
            // The app's own page: Battery, then Unrestricted. It needs no special permission.
            startActivity(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.fromParts("package", packageName, null)))
        }
    }

    /** Read again each time the app comes back, so returning from the settings updates the hint at once. */
    override fun onResume() {
        super.onResume()
        val restricted = !getSystemService(PowerManager::class.java).isIgnoringBatteryOptimizations(packageName)
        if (restricted != RecorderRuntime.batteryRestricted) {
            RecorderRuntime.batteryRestricted = restricted
            log("battery restricted=$restricted")
            RecorderEvents.emit()
        }
    }

    private suspend fun requestSensorPermissions(): Boolean {
        if (hasSensorPermissions()) return true
        if (sensorPermissionRequest != null) throw FlutterError("busy", "A permission request is already open.")
        return suspendCancellableCoroutine { request ->
            sensorPermissionRequest = request
            requestPermissions(
                arrayOf(
                    Manifest.permission.BLUETOOTH_SCAN,
                    Manifest.permission.BLUETOOTH_CONNECT,
                ),
                SENSOR_PERMISSION_REQUEST,
            )
        }
    }

    private fun hasSensorPermissions(): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.S ||
            (
                checkSelfPermission(Manifest.permission.BLUETOOTH_SCAN) ==
                    PackageManager.PERMISSION_GRANTED &&
                    checkSelfPermission(Manifest.permission.BLUETOOTH_CONNECT) ==
                    PackageManager.PERMISSION_GRANTED
            )

    private suspend fun scanSensors(): List<SensorMessage> {
        if (!hasSensorPermissions()) {
            throw FlutterError("bluetooth_denied", "Allow nearby devices to find a heart-rate strap.")
        }
        if (sensorScanner != null) throw FlutterError("busy", "A scan is already running.")
        val scanner = HeartRateScanner(this)
        scanner.start()?.let { throw FlutterError(it, sensorErrorText(it)) }
        sensorScanner = scanner
        try {
            delay(SENSOR_SCAN_MS)
        } finally {
            if (sensorScanner === scanner) sensorScanner = null
        }
        // Empty when the activity closed during the scan: onDestroy stopped it already.
        val found = scanner.stop().map { it.toMessage() }
        log("sensor scan found ${found.size} strap(s)")
        return found
    }

    private fun sensorErrorText(code: String): String = when (code) {
        "bluetooth_off" -> "Turn on Bluetooth to find a heart-rate strap."
        "bluetooth_denied" -> "Allow nearby devices to find a heart-rate strap."
        "unsupported" -> "This phone has no Bluetooth LE."
        else -> "Could not search for a heart-rate strap."
    }

    private fun recorderStartProblem(): String? {
        if (checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            return "permission"
        }
        val manager = getSystemService(Context.LOCATION_SERVICE) as LocationManager
        if (!manager.isProviderEnabled(LocationManager.GPS_PROVIDER)) return "gps_off"
        return null
    }

    private fun startRecorderService(
        action: String,
        foreground: Boolean,
        autoPause: Boolean = true,
        rideType: String = "road",
        ebike: Boolean = false,
        accountId: String? = null,
        followedRouteId: String? = null,
    ) {
        log(
            "starting recorder service action=$action foreground=$foreground " +
                "autoPause=$autoPause rideType=$rideType ebike=$ebike account=$accountId",
        )
        val intent = Intent(this, RecorderService::class.java)
            .setAction(action)
            .putExtra(RecorderService.EXTRA_AUTO_PAUSE, autoPause)
            .putExtra(RecorderService.EXTRA_RIDE_TYPE, rideType)
            .putExtra(RecorderService.EXTRA_EBIKE, ebike)
        if (accountId != null) intent.putExtra(RecorderService.EXTRA_ACCOUNT_ID, accountId)
        if (followedRouteId != null) intent.putExtra(RecorderService.EXTRA_FOLLOWED_ROUTE_ID, followedRouteId)
        if (foreground) {
            startForegroundService(intent)
        } else {
            startService(intent)
        }
    }

    private suspend fun requestRecorderPermissions(): Boolean {
        val missing = buildList {
            if (checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION) !=
                PackageManager.PERMISSION_GRANTED
            ) {
                add(Manifest.permission.ACCESS_FINE_LOCATION)
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
                checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
                PackageManager.PERMISSION_GRANTED
            ) {
                add(Manifest.permission.POST_NOTIFICATIONS)
            }
        }

        if (missing.isEmpty()) return true
        if (permissionRequest != null) throw FlutterError("busy", "A permission request is already open.")
        return suspendCancellableCoroutine { request ->
            permissionRequest = request
            requestPermissions(missing.toTypedArray(), PERMISSION_REQUEST)
        }
    }

    override fun onDestroy() {
        sensorScanner?.stop()
        sensorScanner = null
        // An open permission dialog belongs to this activity; the app asks again from the next one.
        permissionRequest?.cancel()
        permissionRequest = null
        sensorPermissionRequest?.cancel()
        sensorPermissionRequest = null
        scope.cancel()
        super.onDestroy()
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == SENSOR_PERMISSION_REQUEST) {
            val granted = hasSensorPermissions()
            log("sensor permission result granted=$granted")
            sensorPermissionRequest?.let {
                sensorPermissionRequest = null
                it.resume(granted)
            }
            return
        }
        if (requestCode != PERMISSION_REQUEST) return

        val locationGranted = checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION) ==
            PackageManager.PERMISSION_GRANTED
        log("permission result locationGranted=$locationGranted")
        permissionRequest?.let {
            permissionRequest = null
            it.resume(locationGranted)
        }
    }

    /** File work can take a moment; the answer goes back on the main thread. */
    private suspend fun <T> inBackground(name: String, action: () -> T): T {
        val value = withContext(Dispatchers.IO) { action() }
        log("$name result: $value")
        return value
    }

    private fun log(message: String) {
        if (debug) Log.d(TAG, message)
    }

    private companion object {
        const val TAG = "VelomineRecorder"
        const val PERMISSION_REQUEST = 73
        const val SENSOR_PERMISSION_REQUEST = 74
        const val SENSOR_SCAN_MS = 8_000L
    }
}
