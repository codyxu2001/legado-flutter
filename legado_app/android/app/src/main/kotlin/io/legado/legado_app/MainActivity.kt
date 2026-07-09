package io.legado.legado_app

import android.content.Intent
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val methodChannelName = "legado/app_link"
    private val eventChannelName = "legado/app_link/events"
    private var eventSink: EventChannel.EventSink? = null
    private var initialPayload: Map<String, Any?>? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        initialPayload = payloadFromIntent(intent)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            methodChannelName,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "getInitialLink" -> result.success(initialPayload)
                else -> result.notImplemented()
            }
        }

        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            eventChannelName,
        ).setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    eventSink = events
                }

                override fun onCancel(arguments: Any?) {
                    eventSink = null
                }
            },
        )
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val payload = payloadFromIntent(intent) ?: return
        eventSink?.success(payload)
    }

    private fun payloadFromIntent(intent: Intent?): Map<String, Any?>? {
        if (intent == null) return null
        return when (intent.action) {
            Intent.ACTION_PROCESS_TEXT -> processTextPayload(intent)
            Intent.ACTION_VIEW -> viewPayload(intent)
            Intent.ACTION_SEND -> sendTextPayload(intent)
            else -> null
        }
    }

    private fun viewPayload(intent: Intent): Map<String, Any?>? {
        val uri = intent.data ?: return null
        val scheme = uri.scheme.orEmpty()
        val mimeType = intent.type
        return if (scheme == "legado" || scheme == "yuedu") {
            mapOf(
                "type" to "link",
                "url" to uri.toString(),
                "timestamp" to System.currentTimeMillis(),
            )
        } else {
            mapOf(
                "type" to "file",
                "uri" to uri.toString(),
                "path" to uri.path,
                "mimeType" to mimeType,
                "timestamp" to System.currentTimeMillis(),
            )
        }
    }

    private fun processTextPayload(intent: Intent): Map<String, Any?> {
        return mapOf(
            "type" to "text",
            "text" to intent.getCharSequenceExtra(Intent.EXTRA_PROCESS_TEXT).orEmpty().toString(),
            "readOnly" to intent.getBooleanExtra(Intent.EXTRA_PROCESS_TEXT_READONLY, true),
            "sourcePackage" to null,
            "timestamp" to System.currentTimeMillis(),
        )
    }

    private fun sendTextPayload(intent: Intent): Map<String, Any?>? {
        val text = intent.getCharSequenceExtra(Intent.EXTRA_TEXT)?.toString() ?: return null
        return mapOf(
            "type" to "text",
            "text" to text,
            "readOnly" to true,
            "sourcePackage" to null,
            "timestamp" to System.currentTimeMillis(),
        )
    }
}
