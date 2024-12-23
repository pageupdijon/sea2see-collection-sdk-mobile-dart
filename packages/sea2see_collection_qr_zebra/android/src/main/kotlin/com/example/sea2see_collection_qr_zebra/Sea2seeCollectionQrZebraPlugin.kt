package com.example.sea2see_collection_qr_zebra

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Bundle
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.EventChannel.StreamHandler
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch


/** Sea2seeCollectionQrZebraPlugin */
class Sea2seeCollectionQrZebraPlugin : FlutterPlugin, StreamHandler,
    MethodCallHandler {
    /// The MethodChannel that will the communication between Flutter and native Android
    ///
    /// This local reference serves to register the plugin with the Flutter Engine and unregister it
    /// when the Flutter Engine is detached from the Activity
    private lateinit var context: Context
    private lateinit var channel: EventChannel
    private var eventSink: EventChannel.EventSink? = null
    private val scope = CoroutineScope(Dispatchers.Main)
    private val intentAction = "sea2see_broadcast_receiver"
    private val intentDataKey = "com.symbol.datawedge.data_string"
    private val myBroadcastReceiver: BroadcastReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            val action = intent.action
            if (action == intentAction) {
                try {
                    if (eventSink != null) {
                        try {
                            println("Broadcast data : ${intent.getStringExtra(intentDataKey)}")
                            scope.launch {
                                eventSink?.success(intent.getStringExtra(intentDataKey))
                            }
                        } catch (e: Exception) {
                            e.printStackTrace()
                        }
                    }
                } catch (e: Exception) {
                    e.printStackTrace()
                }
            }
        }
    }

    private var isScannerEnabled = false;

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        try {
            channel =
                EventChannel(
                    flutterPluginBinding.binaryMessenger,
                    "sea2see_collection_qr_zebra_stream"
                )
            channel.setStreamHandler(this)
            context = flutterPluginBinding.applicationContext
            createDWProfile()
            val filter = IntentFilter()
            filter.addCategory(Intent.CATEGORY_DEFAULT)
            filter.addAction(intentAction)
            context.registerReceiver(
                myBroadcastReceiver,
                filter,
                Context.RECEIVER_EXPORTED,
            )
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method == "scanQrCode") {
            val dwIntent = Intent()
            dwIntent.setAction("com.symbol.datawedge.api.ACTION")
            if (isScannerEnabled) {
                dwIntent.putExtra("com.symbol.datawedge.api.SCANNER_INPUT_PLUGIN", "DISABLE_PLUGIN")
            } else {
                dwIntent.putExtra("com.symbol.datawedge.api.SCANNER_INPUT_PLUGIN", "ENABLE_PLUGIN")
            }
            context.sendBroadcast(dwIntent)
            isScannerEnabled = !isScannerEnabled
            result.success(isScannerEnabled)
        } else {
            result.notImplemented()
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setStreamHandler(null)
    }


    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        eventSink = events
    }

    override fun onCancel(arguments: Any?) {

    }

    private fun createDWProfile() {
        try {
            val i = Intent()
            val bundlePluginConfig = ArrayList<Bundle>()

            val bConfigIntent = Bundle()
            val bParamsIntent = Bundle()
            val mainBundle = Bundle()
            val appBundle = Bundle()

            bConfigIntent.putString("PLUGIN_NAME", "INTENT")
            bConfigIntent.putString("RESET_CONFIG", "true")
            bParamsIntent.putString("intent_output_enabled", "true")
            bParamsIntent.putString("intent_action", intentAction)
            bParamsIntent.putString("intent_category", Intent.CATEGORY_DEFAULT)
            bParamsIntent.putInt("intent_delivery", 2);

            bConfigIntent.putBundle("PARAM_LIST", bParamsIntent);
            bundlePluginConfig.add(bConfigIntent)
            mainBundle.putParcelableArrayList("PLUGIN_CONFIG", bundlePluginConfig)
            appBundle.putString("PACKAGE_NAME", context.packageName)
            appBundle.putStringArray("ACTIVITY_LIST", arrayOf("*"))
            mainBundle.putParcelableArray(
                "APP_LIST",
                arrayOf(appBundle)
            )
            mainBundle.putString("PROFILE_NAME", "sea2see_profile")
            mainBundle.putString("PROFILE_ENABLED", "true")
            mainBundle.putString("CONFIG_MODE", "CREATE_IF_NOT_EXIST")
            mainBundle.putString("RESET_CONFIG", "true")

            i.setAction("com.symbol.datawedge.api.ACTION")
            i.setPackage("com.symbol.datawedge")
            i.putExtra("com.symbol.datawedge.api.SET_CONFIG", mainBundle)
            i.putExtra("SEND_RESULT", "COMPLETE_RESULT")
            i.putExtra(
                "COMMAND_IDENTIFIER", "CREATE_PROFILE"
            )
            i.putExtra("com.symbol.datawedge.api.SCANNER_INPUT_PLUGIN", "DISABLE_PLUGIN")
            context.sendBroadcast(i)
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }
}
