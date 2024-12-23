package com.example.sea2see_collection_qr_common

import android.content.Context
import com.google.mlkit.vision.codescanner.GmsBarcodeScanner
import com.google.mlkit.vision.codescanner.GmsBarcodeScanning
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch

/** Sea2seeCollectionQrCommonPlugin */
class Sea2seeCollectionQrCommonPlugin : FlutterPlugin, EventChannel.StreamHandler,
    MethodCallHandler {
    /// The MethodChannel that will the communication between Flutter and native Android
    ///
    /// This local reference serves to register the plugin with the Flutter Engine and unregister it
    /// when the Flutter Engine is detached from the Activity

    private lateinit var context: Context
    private lateinit var eventChannel: EventChannel
    private lateinit var methodChannel: MethodChannel
    private lateinit var scanner: GmsBarcodeScanner
    private var eventSink: EventChannel.EventSink? = null
    private val scope = CoroutineScope(Dispatchers.Main)

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        eventChannel =
            EventChannel(
                flutterPluginBinding.binaryMessenger,
                "sea2see_collection_qr_common_stream"
            )
        eventChannel.setStreamHandler(this)
        methodChannel =
            MethodChannel(flutterPluginBinding.binaryMessenger, "sea2see_collection_qr_common")
        methodChannel.setMethodCallHandler(this)
        context = flutterPluginBinding.applicationContext
        scanner = GmsBarcodeScanning.getClient(context)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method == "scanQrCode") {
            scanner.startScan().addOnSuccessListener {
                scope.launch {
                    eventSink?.success(it.rawValue)
                    result.success(true)
                }
            }
        } else {
            result.notImplemented()
        }
    }


    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        eventSink = events
    }

    override fun onCancel(arguments: Any?) {
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        eventChannel.setStreamHandler(null)
        methodChannel.setMethodCallHandler(null)
    }
}
