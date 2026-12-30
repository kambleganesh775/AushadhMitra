package org.aushadh.aushadh_mitra

import android.app.Activity
import android.content.ClipData
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.DocumentsContract
import android.provider.OpenableColumns
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.IOException
import kotlin.concurrent.thread

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        super.onCreate(savedInstanceState)
        if (savedInstanceState == null) wakeForReminder(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        wakeForReminder(intent)
    }

    // Keep the diary behind the system lock, including during cold starts.
    @Suppress("DEPRECATION")
    private fun wakeForReminder(source: Intent) {
        if (source.action != "SELECT_NOTIFICATION" || source.getStringExtra("payload").isNullOrEmpty()) return
        val lock = getSystemService(KEYGUARD_SERVICE) as android.app.KeyguardManager
        if (!lock.isKeyguardLocked) return
        if (Build.VERSION.SDK_INT >= 27) setTurnScreenOn(true)
        else window.addFlags(android.view.WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON)
        if (Build.VERSION.SDK_INT >= 26) lock.requestDismissKeyguard(this, null)
    }

    @Suppress("DEPRECATION")
    override fun onStop() {
        super.onStop()
        if (Build.VERSION.SDK_INT >= 27) setTurnScreenOn(false)
        else window.clearFlags(android.view.WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON)
    }

    private data class Request(
        val result: MethodChannel.Result,
        val export: ByteArray?,
        val limit: Int,
    )

    private val documentRequest = 4912
    private var pending: Request? = null
    private var lastDocument: Uri? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "aushadh_mitra/device")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "fullScreenAllowed" -> result.success(Build.VERSION.SDK_INT < 34 ||
                        getSystemService(android.app.NotificationManager::class.java).canUseFullScreenIntent())
                    "version" -> result.success(packageManager.getPackageInfo(packageName, 0).versionName)
                    "alarmSound" -> {
                        val uri = runCatching {
                            android.media.RingtoneManager.getActualDefaultRingtoneUri(
                                this,
                                android.media.RingtoneManager.TYPE_ALARM,
                            ) ?: android.media.RingtoneManager.getDefaultUri(
                                android.media.RingtoneManager.TYPE_ALARM,
                            ) ?: android.media.RingtoneManager.getDefaultUri(
                                android.media.RingtoneManager.TYPE_NOTIFICATION,
                            )
                        }.getOrNull()
                        result.success(uri?.toString())
                    }
                    "notifications", "appSettings" -> {
                        val options = mutableListOf<Intent>()
                        if (call.method == "notifications" && Build.VERSION.SDK_INT >= 26) {
                            val channel = call.arguments as? String
                            if (channel != null) {
                                options.add(Intent(android.provider.Settings.ACTION_CHANNEL_NOTIFICATION_SETTINGS)
                                    .putExtra(android.provider.Settings.EXTRA_APP_PACKAGE, packageName)
                                    .putExtra(android.provider.Settings.EXTRA_CHANNEL_ID, channel))
                            }
                            options.add(Intent(android.provider.Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                                .putExtra(android.provider.Settings.EXTRA_APP_PACKAGE, packageName))
                        }
                        options.add(Intent(android.provider.Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                            Uri.fromParts("package", packageName, null)))
                        val opened = options.any { runCatching { startActivity(it) }.isSuccess }
                        if (opened) result.success(null)
                        else result.error("unavailable", null, null)
                    }
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "aushadh_mitra/backup_files")
            .setMethodCallHandler { call, result ->
                if (call.method == "sharePdf") {
                    val bytes = call.argument<ByteArray>("bytes")
                    val rawName = call.argument<String>("name") ?: "health-report.pdf"
                    val shareText = call.argument<String>("text")
                    val chooserTitle = call.argument<String>("title") ?: "Share PDF report"
                    if (bytes == null || bytes.isEmpty()) {
                        result.error("invalid_request", null, null)
                        return@setMethodCallHandler
                    }
                    val safeName = rawName.replace(Regex("[^A-Za-z0-9._-]"), "_")
                        .trimStart('.')
                        .ifEmpty { "health-report" }
                        .let { if (it.endsWith(".pdf", ignoreCase = true)) it else "$it.pdf" }
                    thread(name = "share-pdf") {
                        try {
                            val dir = File(cacheDir, "shared_reports")
                            if (!dir.exists()) dir.mkdirs()
                            dir.listFiles()?.forEach { old -> runCatching { old.delete() } }
                            val file = File(dir, safeName)
                            file.writeBytes(bytes)
                            val uri = FileProvider.getUriForFile(
                                this,
                                "$packageName.fileprovider",
                                file,
                            )
                            val intent = Intent(Intent.ACTION_SEND).apply {
                                type = "application/pdf"
                                putExtra(Intent.EXTRA_STREAM, uri)
                                if (!shareText.isNullOrBlank()) {
                                    putExtra(Intent.EXTRA_TEXT, shareText)
                                }
                                clipData = ClipData.newRawUri("report", uri)
                                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                            }
                            runOnUiThread {
                                try {
                                    startActivity(Intent.createChooser(intent, chooserTitle))
                                    result.success(true)
                                } catch (_: Exception) {
                                    result.error("share_unavailable", null, null)
                                }
                            }
                        } catch (_: Exception) {
                            runOnUiThread { result.error("file_error", null, null) }
                        }
                    }
                    return@setMethodCallHandler
                }
                if (call.method != "save" && call.method != "open") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                if (pending != null) {
                    result.error("busy", null, null)
                    return@setMethodCallHandler
                }
                val saving = call.method == "save"
                val bytes = call.argument<ByteArray>("bytes")
                val limit = call.argument<Int>("limit")
                if (limit == null || limit <= 0 || (saving && bytes == null)) {
                    result.error("invalid_request", null, null)
                    return@setMethodCallHandler
                }
                val action = if (saving) Intent.ACTION_CREATE_DOCUMENT else Intent.ACTION_OPEN_DOCUMENT
                val picker = Intent(action).apply {
                    addCategory(Intent.CATEGORY_OPENABLE)
                    // Existing .ambackup files may be reported as JSON, text or binary.
                    val mime = call.argument<String>("mime") ?: "application/octet-stream"
                    type = if (saving) mime else "*/*"
                    putExtra(Intent.EXTRA_LOCAL_ONLY, true)
                    if (saving) putExtra(Intent.EXTRA_TITLE, call.argument<String>("name"))
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        lastDocument?.let { putExtra(DocumentsContract.EXTRA_INITIAL_URI, it) }
                    }
                }
                pending = Request(result, bytes, limit)
                try {
                    startActivityForResult(picker, documentRequest)
                } catch (_: Exception) {
                    pending = null
                    result.error("picker_unavailable", null, null)
                }
            }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != documentRequest) {
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        val request = pending ?: return
        pending = null
        val uri = data?.data
        if (resultCode == Activity.RESULT_CANCELED) {
            request.result.success(null)
            return
        }
        if (resultCode != Activity.RESULT_OK || uri == null || uri.scheme != "content") {
            request.result.error("file_error", null, null)
            return
        }

        // Perform document I/O off the UI thread. Only open the selected URI.
        thread(name = "backup-document") {
            try {
                val response: Any = if (request.export != null) {
                    val stream = contentResolver.openOutputStream(uri) ?: throw IOException()
                    stream.use { it.write(request.export) }
                    true
                } else {
                    val input = contentResolver.openInputStream(uri) ?: throw IOException()
                    val output = ByteArrayOutputStream()
                    input.use {
                        val buffer = ByteArray(64 * 1024)
                        while (true) {
                            val count = it.read(buffer)
                            if (count < 0) break
                            if (count > request.limit - output.size()) {
                                runOnUiThread { request.result.error("too_large", null, null) }
                                return@thread
                            }
                            output.write(buffer, 0, count)
                        }
                    }
                    val name = runCatching {
                        contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
                            ?.use { if (it.moveToFirst()) it.getString(0) else null }
                    }.getOrNull()
                    mapOf("name" to name, "bytes" to output.toByteArray())
                }
                runOnUiThread {
                    lastDocument = uri
                    request.result.success(response)
                }
            } catch (_: Exception) {
                runOnUiThread { request.result.error("file_error", null, null) }
            }
        }
    }
}
