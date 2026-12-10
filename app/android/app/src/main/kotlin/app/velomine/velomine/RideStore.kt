package app.velomine.velomine

import android.content.Context
import android.content.pm.ApplicationInfo
import android.util.AtomicFile
import android.util.Log
import org.json.JSONObject
import java.io.BufferedWriter
import java.io.File
import java.io.FileWriter
import java.util.UUID

/**
 * Local rides on the phone:
 *
 *   rides/<id>/ride.json   state and summary
 *   rides/<id>/raw.jsonl   samples and start/pause/resume/stop markers, flushed as they happen
 *   rides/<id>/ride.fit    assembled once the ride is finished
 *
 * Nothing here talks to the server; the upload queue is a later slice.
 */
class RideStore(context: Context) {
    private val ridesDir = File(context.noBackupFilesDir, "rides")
    private val debug = (context.applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE) != 0

    fun create(
        startedAt: Long = System.currentTimeMillis(),
        rideType: String = "road",
        ebike: Boolean = false,
        accountId: String? = null,
        followedRouteId: String? = null,
    ): ActiveRide {
        val id = UUID.randomUUID().toString()
        val dir = File(ridesDir, id).apply { mkdirs() }
        val ride = ActiveRide(id, dir, startedAt, offsetMinutes(startedAt), rideType, ebike, accountId, followedRouteId)
        log(
            "create ride $id dir=${dir.absolutePath} startedAt=$startedAt " +
                "offset=${ride.offsetMinutes} rideType=$rideType ebike=$ebike account=$accountId",
        )
        ride.event("start", startedAt)
        save(ride, "recording", endedAt = null, error = null)
        return ride
    }

    fun save(
        ride: ActiveRide,
        state: String,
        endedAt: Long?,
        error: String?,
        distanceM: Double = ride.distanceM,
        movingMs: Long = ride.movingMs,
    ) {
        val json = JSONObject()
            .put("id", ride.id)
            .put("startedAt", ride.startedAt)
            .put("endedAt", endedAt)
            .put("state", state)
            .put("distanceM", distanceM)
            .put("movingS", movingMs / 1000.0)
            .put("timeZoneOffsetMinutes", ride.offsetMinutes)
            .put("rideType", ride.rideType)
            .put("ebike", ride.ebike)
            .put("error", error)
        if (ride.accountId != null) json.put("accountId", ride.accountId)
        // Kept beside the ride, never logged: it is the rider's own choice of route.
        if (ride.followedRouteId != null) json.put("followedRouteId", ride.followedRouteId)
        log(
            "save ride ${ride.id} state=$state endedAt=$endedAt distance=$distanceM " +
                "movingMs=$movingMs error=$error",
        )
        writeSidecar(ride.dir, json)
    }

    fun interrupt(ride: ActiveRide) {
        log("interrupt ride ${ride.id}")
        ride.close()
        save(
            ride,
            "interrupted",
            endedAt = System.currentTimeMillis(),
            error = null,
        )
    }

    /** Finishes a ride from its raw file. Used at stop and to recover an interrupted ride. */
    fun finalize(id: String): Map<String, Any?> {
        log("finalize $id requested")
        val dir = rideDir(id) ?: return failed(id, "not_found")
        val sidecar = readSidecar(dir) ?: return failed(id, "not_found")
        if (RecorderRuntime.isRunning && RecorderRuntime.rideId == id) {
            log("finalize $id refused: still recording")
            return mapOf("id" to id, "state" to "recording", "error" to "still_recording")
        }

        val parsed = readRaw(dir)
        val samples = parsed.samples.map { it.withoutUnreliablePosition() }
        log(
            "finalize $id parsed samples=${parsed.samples.size} usable=${samples.size} " +
                "events=${parsed.events.size} start=${parsed.startMs} end=${parsed.endMs}",
        )
        if (samples.size < 2) {
            log("finalize $id failed: too few samples")
            return writeFailed(dir, sidecar, "too_short")
        }

        val startedAt = parsed.startMs ?: sidecar.optLong("startedAt")
        val endedAt = parsed.endMs ?: parsed.samples.last().timeMs
        val ride = RawRide(
            startMs = startedAt,
            endMs = endedAt,
            offsetMinutes = sidecar.optInt("timeZoneOffsetMinutes", 0),
            samples = samples,
            events = parsed.events,
            rideType = sidecar.optString("rideType", "road"),
            ebike = sidecar.optBoolean("ebike", false),
        )

        return try {
            File(dir, FIT_FILE).writeBytes(FitEncoder.encode(ride))
            log(
                "finalize $id wrote ${FIT_FILE} distance=${ride.distanceM} " +
                    "movingMs=${ride.movingMs} elapsedMs=${ride.elapsedMs}",
            )
            val map = sidecar(dir).apply {
                put("endedAt", endedAt)
                put("state", "ready")
                put("distanceM", ride.distanceM)
                put("movingS", ride.movingMs / 1000.0)
                put("error", null)
            }
            writeSidecar(dir, map)
            map.toMap()
        } catch (e: Exception) {
            log("finalize $id failed writing FIT: $e")
            writeFailed(dir, sidecar, "fit_failed")
        }
    }

    /**
     * Local rides. With [claimFor], a sidecar without an account id is claimed for that member first, and only that
     * member's rides are returned. The background worker does the same with the id the server reports for its token.
     */
    fun list(claimFor: String? = null): List<Map<String, Any?>> {
        val dirs = ridesDir.listFiles()?.filter { it.isDirectory } ?: emptyList()
        val rides = dirs
            .mapNotNull { dir ->
                readSidecar(dir)?.let { map ->
                    if (claimFor != null && map.optString("accountId").isEmpty()) {
                        map.put("accountId", claimFor)
                        writeSidecar(dir, map)
                        log("list: claimed ${map.optString("id")} for $claimFor")
                    }
                    // A recording state is only live while the service is running. Otherwise it was interrupted.
                    if (!RecorderRuntime.isRunning &&
                        (map.optString("state") == "recording" || map.optString("state") == "paused")
                    ) {
                        map.put("state", "interrupted")
                    }
                    readUpload(dir)?.let { upload ->
                        map.put("uploadState", upload.optString("state"))
                        map.put(
                            "serverRideId",
                            if (upload.isNull("serverRideId")) null else upload.getString("serverRideId"),
                        )
                        map.put(
                            "uploadError",
                            if (upload.isNull("error")) null else upload.getString("error"),
                        )
                        map.put("uploadAttempts", upload.optInt("attempts", 0))
                    }
                    map.toMap()
                }
            }
            .filter { claimFor == null || it["accountId"] == claimFor }
            .sortedByDescending { (it["startedAt"] as? Number)?.toLong() ?: 0L }
        log("list: ${rides.size} ride(s) running=${RecorderRuntime.isRunning}")
        for (ride in rides) {
            log(
                "list: id=${ride["id"]} state=${ride["state"]} " +
                    "startedAt=${ride["startedAt"]} endedAt=${ride["endedAt"]} " +
                    "distance=${ride["distanceM"]} moving=${ride["movingS"]}",
            )
        }
        return rides
    }

    /** A place in the rides folder to copy a received file into before it is known to be a ride. */
    fun newTemporaryFile(): File {
        ridesDir.mkdirs()
        return File.createTempFile("incoming", ".tmp", ridesDir)
    }

    /**
     * Keeps a ride file received from another app as a ready ride, so the upload queue sends it like a recorded one.
     * [source] is already a copy in the app's own storage; it moves into the ride's folder. [id] comes from the
     * file's content, so the same file received twice is one ride: false means it is already here.
     * The ride has no account until the member signed in on this phone lists it, like rides recorded before accounts.
     */
    fun addFile(id: String, source: File, fileName: String): Boolean {
        val dir = File(ridesDir, id)
        if (File(dir, SIDECAR).exists()) {
            log("addFile $id: already here")
            source.delete()
            return false
        }
        dir.mkdirs()
        val target = File(dir, FIT_FILE)
        if (!source.renameTo(target)) {
            source.copyTo(target, overwrite = true)
            source.delete()
        }
        val now = System.currentTimeMillis()
        writeSidecar(
            dir,
            JSONObject()
                .put("id", id)
                .put("startedAt", now)
                .put("endedAt", now)
                .put("state", "ready")
                .put("distanceM", 0.0)
                .put("movingS", 0.0)
                .put("timeZoneOffsetMinutes", offsetMinutes(now))
                .put("fileName", fileName)
                .put("imported", true),
        )
        log("addFile $id: kept $fileName (${target.length()} bytes)")
        return true
    }

    /** The name a received file arrived with, so the server lists the ride under it. */
    fun fileName(id: String): String? {
        val dir = rideDir(id) ?: return null
        return readSidecar(dir)?.optString("fileName")?.takeIf { it.isNotEmpty() }
    }

    fun delete(id: String): Boolean {
        log("delete $id requested")
        val dir = rideDir(id) ?: return false
        if (RecorderRuntime.isRunning && RecorderRuntime.rideId == id) {
            log("delete $id refused: still recording")
            return false
        }
        val deleted = dir.deleteRecursively()
        log("delete $id -> $deleted")
        return deleted
    }

    fun read(id: String): Map<String, Any?>? {
        val dir = rideDir(id) ?: return null
        return readSidecar(dir)?.toMap()
    }

    /** The finished FIT, for the upload queue. */
    fun readFit(id: String): ByteArray? {
        val dir = rideDir(id) ?: return null
        val file = File(dir, FIT_FILE)
        if (!file.exists()) {
            log("readFit $id: no FIT file")
            return null
        }
        val bytes = file.readBytes()
        log("readFit $id: ${bytes.size} bytes")
        return bytes
    }

    /**
     * Where the upload got to. Kept in a separate file so the recording sidecar can be rewritten while a ride is
     * uploading. The Dart queue and the background worker both update it.
     */
    fun markUpload(
        id: String,
        state: String,
        serverRideId: String? = null,
        error: String? = null,
        attempts: Int? = null,
    ) {
        val dir = rideDir(id) ?: return
        val json = readUpload(dir) ?: JSONObject()
        json.put("state", state)
        if (serverRideId != null) json.put("serverRideId", serverRideId)
        if (error != null) json.put("error", error) else json.remove("error")
        if (attempts != null) json.put("attempts", attempts)
        writeUpload(dir, json)
        log("upload state $id -> $state server=$serverRideId error=$error attempts=$attempts")
    }

    private fun failed(id: String, error: String): Map<String, Any?> =
        mapOf("id" to id, "state" to "failed", "error" to error)

    private fun writeFailed(dir: File, sidecar: JSONObject, error: String): Map<String, Any?> {
        val map = sidecar.apply {
            put("state", "failed")
            put("error", error)
        }
        writeSidecar(dir, map)
        return map.toMap()
    }

    private fun writeSidecar(dir: File, json: JSONObject) = writeJson(File(dir, SIDECAR), json)

    private fun sidecar(dir: File) = readSidecar(dir) ?: JSONObject()

    private fun readSidecar(dir: File): JSONObject? = readJson(File(dir, SIDECAR))

    private fun readUpload(dir: File): JSONObject? = readJson(File(dir, UPLOAD_FILE))

    private fun writeUpload(dir: File, json: JSONObject) = writeJson(File(dir, UPLOAD_FILE), json)

    /** Written whole or not at all, and synced to disk, so a crash or a full disk never leaves half a file. */
    private fun writeJson(file: File, json: JSONObject) {
        val atomic = AtomicFile(file)
        val out = atomic.startWrite()
        try {
            out.write(json.toString().toByteArray())
            atomic.finishWrite(out)
        } catch (e: Exception) {
            atomic.failWrite(out)
            throw e
        }
    }

    private fun readJson(file: File): JSONObject? = try {
        if (file.exists()) JSONObject(String(AtomicFile(file).readFully())) else null
    } catch (_: Exception) {
        null
    }

    private fun rideDir(id: String): File? {
        if (id.isBlank() || id.contains('/') || id.contains('\\')) return null
        val dir = File(ridesDir, id)
        return if (dir.isDirectory && dir.parentFile == ridesDir) dir else null
    }

    private data class Parsed(
        val startMs: Long?,
        val endMs: Long?,
        val samples: List<RawSample>,
        val events: List<RawEvent>,
    )

    private fun readRaw(dir: File): Parsed {
        val file = File(dir, RAW_FILE)
        if (!file.exists()) return Parsed(null, null, emptyList(), emptyList())

        val samples = mutableListOf<RawSample>()
        val events = mutableListOf<RawEvent>()
        var startMs: Long? = null
        var endMs: Long? = null

        file.forEachLine { line ->
            if (line.isBlank()) return@forEachLine
            try {
                val json = JSONObject(line)
                val time = json.optLong("t")
                when (json.optString("type")) {
                    "sample" -> samples += RawSample(
                        timeMs = time,
                        latitude = json.doubleOrNull("lat"),
                        longitude = json.doubleOrNull("lon"),
                        altitude = json.doubleOrNull("alt"),
                        speed = json.doubleOrNull("speed"),
                        accuracy = json.doubleOrNull("accuracy"),
                        heartRate = json.intOrNull("hr"),
                    )
                    "start", "pause", "resume", "stop" -> {
                        val kind = json.optString("type")
                        events += RawEvent(kind, time)
                        if (kind == "start") startMs = time
                        if (kind == "stop") endMs = time
                    }
                }
            } catch (_: Exception) {
                // Skip one damaged line rather than losing the whole ride.
            }
        }

        val lastTime = maxOf(
            samples.lastOrNull()?.timeMs ?: 0L,
            events.lastOrNull()?.timeMs ?: 0L,
        )
        return Parsed(
            startMs = startMs,
            endMs = endMs ?: lastTime.takeIf { it > 0 },
            samples = samples.sortedBy { it.timeMs },
            events = events.sortedBy { it.timeMs },
        )
    }

    private fun JSONObject.doubleOrNull(key: String): Double? =
        if (isNull(key)) null else getDouble(key)

    private fun JSONObject.intOrNull(key: String): Int? =
        if (!has(key) || isNull(key)) null else getInt(key)

    private fun offsetMinutes(epochMillis: Long): Int =
        java.util.TimeZone.getDefault().getOffset(epochMillis) / 60_000

    private fun log(message: String) {
        if (debug) Log.d(TAG, message)
    }

    private fun JSONObject.toMap(): Map<String, Any?> {
        val result = mutableMapOf<String, Any?>()
        for (key in keys()) {
            // `get` must be called on the JSONObject, not on the result map.
            result[key] = if (isNull(key)) null else get(key)
        }
        return result
    }

    companion object {
        private const val TAG = "VelomineRecorder"
        private const val SIDECAR = "ride.json"
        private const val UPLOAD_FILE = "upload.json"
        private const val RAW_FILE = "raw.jsonl"
        private const val FIT_FILE = "ride.fit"
    }
}

/** A ride that is being recorded. Its writer is flushed after every line so a crash loses at most one sample. */
class ActiveRide(
    val id: String,
    val dir: File,
    val startedAt: Long,
    val offsetMinutes: Int,
    val rideType: String,
    val ebike: Boolean,
    val accountId: String? = null,
    val followedRouteId: String? = null,
) {
    private val writer = BufferedWriter(FileWriter(File(dir, "raw.jsonl"), true))

    @Volatile
    var distanceM: Double = 0.0

    @Volatile
    var movingMs: Long = 0L

    @Synchronized
    fun sample(sample: RawSample) {
        val json = JSONObject()
            .put("type", "sample")
            .put("t", sample.timeMs)
            .put("lat", sample.latitude ?: JSONObject.NULL)
            .put("lon", sample.longitude ?: JSONObject.NULL)
            .put("alt", sample.altitude ?: JSONObject.NULL)
            .put("speed", sample.speed ?: JSONObject.NULL)
            .put("accuracy", sample.accuracy ?: JSONObject.NULL)
            .put("hr", sample.heartRate ?: JSONObject.NULL)
        write(json)
    }

    @Synchronized
    fun event(kind: String, timeMs: Long) {
        write(JSONObject().put("type", kind).put("t", timeMs))
    }

    @Synchronized
    fun close() {
        runCatching { writer.flush() }
        runCatching { writer.close() }
    }

    private fun write(json: JSONObject) {
        writer.write(json.toString())
        writer.newLine()
        writer.flush()
    }
}

/**
 * A ride's sidecar (with its upload state, as [RideStore.list] and [RideStore.finalize] return it) as the app reads
 * it. The sidecar is JSON written over several app versions, so a missing field takes the value an older ride meant.
 */
fun localRideMessage(map: Map<String, Any?>): LocalRideMessage = LocalRideMessage(
    id = map["id"] as? String ?: "",
    startedAt = (map["startedAt"] as? Number)?.toLong() ?: 0L,
    endedAt = (map["endedAt"] as? Number)?.toLong(),
    state = map["state"] as? String ?: "interrupted",
    distanceM = (map["distanceM"] as? Number)?.toDouble() ?: 0.0,
    movingS = (map["movingS"] as? Number)?.toDouble() ?: 0.0,
    rideType = map["rideType"] as? String,
    accountId = map["accountId"] as? String,
    error = map["error"] as? String,
    uploadState = map["uploadState"] as? String,
    serverRideId = map["serverRideId"] as? String,
    uploadError = map["uploadError"] as? String,
    uploadAttempts = (map["uploadAttempts"] as? Number)?.toLong() ?: 0L,
    imported = map["imported"] as? Boolean ?: false,
    followedRouteId = map["followedRouteId"] as? String,
)
