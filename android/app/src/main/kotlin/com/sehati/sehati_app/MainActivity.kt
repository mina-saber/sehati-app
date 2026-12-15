package com.sehati.sehati_app

import android.Manifest
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class MainActivity : FlutterActivity(), SensorEventListener {
    companion object {
        private const val FILE_EXPORT_CHANNEL = "com.sehati/file_export"
        private const val STEP_TRACKER_CHANNEL = "com.sehati/step_tracker"
        private const val STEP_STREAM_CHANNEL = "com.sehati/step_stream"
        private const val ACTIVITY_RECOGNITION_REQ_CODE = 4201
        private const val PREFS_STEPS = "sehati_pedometer_prefs"
        private const val KEY_DATE = "baseline_date"
        private const val KEY_BASE = "baseline_sensor_total"
        private const val KEY_ACCUM = "accumulated_before_reboot"
        private const val KEY_LAST_SENSOR = "last_sensor_total"
    }

    private var sensorManager: SensorManager? = null
    private var stepCounterSensor: Sensor? = null
    private var isListeningSteps = false
    private var stepEventSink: EventChannel.EventSink? = null
    private var pendingStepSyncResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        sensorManager = getSystemService(Context.SENSOR_SERVICE) as? SensorManager
        stepCounterSensor = sensorManager?.getDefaultSensor(Sensor.TYPE_STEP_COUNTER)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            FILE_EXPORT_CHANNEL
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "saveToDownloads" -> {
                    val fileName = call.argument<String>("fileName")
                    val mimeType = call.argument<String>("mimeType") ?: "application/octet-stream"
                    val bytes = call.argument<ByteArray>("bytes")
                    if (fileName.isNullOrBlank() || bytes == null) {
                        result.error("INVALID_ARGS", "Missing fileName or bytes", null)
                        return@setMethodCallHandler
                    }
                    try {
                        val saved = saveExportToDownloads(fileName, mimeType, bytes)
                        result.success(saved)
                    } catch (e: Exception) {
                        result.error("SAVE_FAILED", e.message, null)
                    }
                }
                "openExportedUri" -> {
                    val uriStr = call.argument<String>("uri")
                    val mimeType = call.argument<String>("mimeType") ?: "*/*"
                    if (uriStr.isNullOrBlank()) {
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    try {
                        val intent = Intent(Intent.ACTION_VIEW).apply {
                            setDataAndType(Uri.parse(uriStr), mimeType)
                            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        }
                        startActivity(intent)
                        result.success(true)
                    } catch (_: Exception) {
                        result.success(false)
                    }
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            STEP_TRACKER_CHANNEL
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "getStepStatus" -> {
                    val hasSensor = stepCounterSensor != null
                    val granted = hasActivityPermission()
                    if (hasSensor && granted) {
                        ensureListeningToSteps()
                    }
                    result.success(buildStepStatusMap(hasSensor, granted))
                }
                "requestAndSyncSteps" -> {
                    val hasSensor = stepCounterSensor != null
                    if (!hasSensor) {
                        result.success(buildStepStatusMap(false, hasActivityPermission()))
                        return@setMethodCallHandler
                    }
                    if (hasActivityPermission()) {
                        ensureListeningToSteps()
                        result.success(buildStepStatusMap(true, true))
                    } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                        pendingStepSyncResult = result
                        ActivityCompat.requestPermissions(
                            this,
                            arrayOf(Manifest.permission.ACTIVITY_RECOGNITION),
                            ACTIVITY_RECOGNITION_REQ_CODE
                        )
                    } else {
                        ensureListeningToSteps()
                        result.success(buildStepStatusMap(true, true))
                    }
                }
                else -> result.notImplemented()
            }
        }

        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            STEP_STREAM_CHANNEL
        ).setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                stepEventSink = events
                if (stepCounterSensor != null && hasActivityPermission()) {
                    ensureListeningToSteps()
                }
            }

            override fun onCancel(arguments: Any?) {
                stepEventSink = null
            }
        })
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == ACTIVITY_RECOGNITION_REQ_CODE) {
            val granted = grantResults.isNotEmpty() &&
                grantResults[0] == PackageManager.PERMISSION_GRANTED
            val hasSensor = stepCounterSensor != null
            if (granted && hasSensor) {
                ensureListeningToSteps()
            }
            pendingStepSyncResult?.success(buildStepStatusMap(hasSensor, granted))
            pendingStepSyncResult = null
        }
    }

    override fun onDestroy() {
        stopListeningToSteps()
        super.onDestroy()
    }

    private fun hasActivityPermission(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return true
        return ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.ACTIVITY_RECOGNITION
        ) == PackageManager.PERMISSION_GRANTED
    }

    private fun ensureListeningToSteps() {
        if (isListeningSteps || stepCounterSensor == null) return
        val registered = sensorManager?.registerListener(
            this,
            stepCounterSensor,
            SensorManager.SENSOR_DELAY_UI
        ) ?: false
        isListeningSteps = registered
    }

    private fun stopListeningToSteps() {
        if (!isListeningSteps) return
        sensorManager?.unregisterListener(this)
        isListeningSteps = false
    }

    override fun onSensorChanged(event: SensorEvent?) {
        if (event?.sensor?.type != Sensor.TYPE_STEP_COUNTER) return
        val totalSinceBoot = event.values.firstOrNull()?.toInt() ?: return
        val todaySteps = updateAndGetTodaySteps(totalSinceBoot)
        stepEventSink?.success(todaySteps)
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {
        // No action required.
    }

    private fun todayDateKey(): String =
        SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())

    private fun readSavedTodaySteps(): Int {
        val prefs = getSharedPreferences(PREFS_STEPS, Context.MODE_PRIVATE)
        val savedDate = prefs.getString(KEY_DATE, null)
        val today = todayDateKey()
        if (savedDate != today) return 0
        val base = prefs.getInt(KEY_BASE, -1)
        val accum = prefs.getInt(KEY_ACCUM, 0)
        val last = prefs.getInt(KEY_LAST_SENSOR, -1)
        if (base < 0 || last < 0) return accum
        return (accum + (last - base)).coerceAtLeast(0)
    }

    private fun updateAndGetTodaySteps(totalSinceBoot: Int): Int {
        val prefs = getSharedPreferences(PREFS_STEPS, Context.MODE_PRIVATE)
        val today = todayDateKey()
        val savedDate = prefs.getString(KEY_DATE, null)
        val prevLastSensor = prefs.getInt(KEY_LAST_SENSOR, -1)

        var base = prefs.getInt(KEY_BASE, -1)
        var accum = prefs.getInt(KEY_ACCUM, 0)

        if (savedDate != today) {
            accum = 0
            // Carry delta from previous sensor reading if device did not reboot today.
            base = if (prevLastSensor in 0..totalSinceBoot) prevLastSensor else totalSinceBoot
        } else {
            if (base < 0) {
                base = totalSinceBoot
            } else if (totalSinceBoot < base) {
                // Device rebooted mid-day; preserve steps recorded prior to reboot.
                val beforeReboot = (prevLastSensor - base).coerceAtLeast(0)
                accum += beforeReboot
                base = totalSinceBoot
            }
        }

        val todaySteps = (accum + (totalSinceBoot - base)).coerceAtLeast(0)
        prefs.edit()
            .putString(KEY_DATE, today)
            .putInt(KEY_BASE, base)
            .putInt(KEY_ACCUM, accum)
            .putInt(KEY_LAST_SENSOR, totalSinceBoot)
            .apply()
        return todaySteps
    }

    private fun buildStepStatusMap(hasSensor: Boolean, granted: Boolean): Map<String, Any> =
        mapOf(
            "available" to hasSensor,
            "permissionGranted" to granted,
            "todaySteps" to readSavedTodaySteps(),
            "listening" to isListeningSteps
        )

    private fun saveExportToDownloads(
        fileName: String,
        mimeType: String,
        bytes: ByteArray
    ): Map<String, String?> {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val resolver = contentResolver
            val values = ContentValues().apply {
                put(MediaStore.Downloads.DISPLAY_NAME, fileName)
                put(MediaStore.Downloads.MIME_TYPE, mimeType)
                put(
                    MediaStore.Downloads.RELATIVE_PATH,
                    "${Environment.DIRECTORY_DOWNLOADS}/SEHATI"
                )
                put(MediaStore.Downloads.IS_PENDING, 1)
            }
            val uri = resolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values)
                ?: throw IllegalStateException("Could not create Download entry")

            try {
                resolver.openOutputStream(uri)?.use { stream ->
                    stream.write(bytes)
                    stream.flush()
                } ?: throw IllegalStateException("Could not open Download output stream")

                val publishValues = ContentValues().apply {
                    put(MediaStore.Downloads.IS_PENDING, 0)
                }
                resolver.update(uri, publishValues, null, null)
                return mapOf(
                    "displayPath" to "Downloads/SEHATI/$fileName",
                    "uri" to uri.toString()
                )
            } catch (e: Exception) {
                resolver.delete(uri, null, null)
                throw e
            }
        }

        val baseDir = getExternalFilesDir(Environment.DIRECTORY_DOWNLOADS) ?: filesDir
        val targetDir = File(baseDir, "SEHATI").apply { mkdirs() }
        val targetFile = File(targetDir, fileName)
        targetFile.writeBytes(bytes)
        return mapOf(
            "displayPath" to targetFile.absolutePath,
            "uri" to null
        )
    }
}
