package com.example.sea2see_collection_qr_common

import android.content.Context
import androidx.annotation.NonNull
import com.google.mlkit.vision.codescanner.GmsBarcodeScanner
import com.google.mlkit.vision.codescanner.GmsBarcodeScanning

import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

/** Sea2seeCollectionQrCommonPlugin */
class Sea2seeCollectionQrCommonPlugin : FlutterPlugin, MethodCallHandler {
    /// The MethodChannel that will the communication between Flutter and native Android
    ///
    /// This local reference serves to register the plugin with the Flutter Engine and unregister it
    /// when the Flutter Engine is detached from the Activity
    private lateinit var context: Context
    private lateinit var channel: MethodChannel
    private lateinit var scanner: GmsBarcodeScanner

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        channel =
            MethodChannel(flutterPluginBinding.binaryMessenger, "sea2see_collection_qr_common")
        channel.setMethodCallHandler(this)
        context = flutterPluginBinding.applicationContext
        scanner = GmsBarcodeScanning.getClient(context)
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        if (call.method == "scanQrCode") {
            scanner.startScan().addOnSuccessListener {
                result.success(it.rawValue)
            }.addOnCanceledListener {
                result.success("Canceled")
            }
        } else {
            result.notImplemented()
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }
}
