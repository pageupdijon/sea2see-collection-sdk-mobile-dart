package com.example.sea2see_collection_suitcase

import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothManager
import android.bluetooth.BluetoothSocket
import android.content.Context
import android.os.Handler
import android.os.Looper
import android.util.Log
import com.pageup.bb.module.serialcomms.BBCommandHandler
import com.pageup.bb.module.serialcomms.BBDefaultComm
import com.pageup.bb.module.serialcomms.command.BBCommand
import com.pageup.bb.module.serialcomms.command.CommandFactory
import com.pageup.bb.uhfbox.commands.BBUHFReaderGotTagsCommand
import com.pageup.bb.uhfbox.commands.BBUHFReaderSetPowerCommand
import com.pageup.bb.uhfbox.commands.BBUHFReaderStartCommand
import com.pageup.bb.uhfbox.commands.BBUHFReaderStopCommand
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.EventChannel.StreamHandler
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import java.io.InputStream
import java.io.OutputStream
import java.util.Properties
import java.util.UUID


/** Sea2seeCollectionSuitcasePlugin */
class Sea2seeCollectionSuitcasePlugin: FlutterPlugin, MethodCallHandler, StreamHandler {
    /// The MethodChannel that will the communication between Flutter and native Android
    ///
    /// This local reference serves to register the plugin with the Flutter Engine and unregister it
    /// when the Flutter Engine is detached from the Activity
    private lateinit var methodChannel : MethodChannel
    private lateinit var eventChannel : EventChannel
    private var eventSink: EventChannel.EventSink? = null
    private val uiThreadHandler: Handler = Handler(Looper.getMainLooper())

    private lateinit var context: Context
    private lateinit var socket: BluetoothSocket

    private val bluetoothManager: BluetoothManager? by lazy { context.getSystemService(Context.BLUETOOTH_SERVICE) as BluetoothManager }
    private val bluetoothAdapter: BluetoothAdapter? by lazy { bluetoothManager?.adapter }

    private var inputStream: InputStream? = null
    private var outputStream: OutputStream? = null

    private var communicator: BBDefaultComm? = null


    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        context = flutterPluginBinding.applicationContext

        methodChannel = MethodChannel(flutterPluginBinding.binaryMessenger, "sea2see_collection_suitcase")
        methodChannel.setMethodCallHandler(this)


        eventChannel = EventChannel(flutterPluginBinding.binaryMessenger, "sea2see_collection_suitcase_stream")
        eventChannel.setStreamHandler(this)


        // Used command and responses must be registered here
//        CommandFactory.addCommand(BBUHFReaderVersionCommand::class.java)
        CommandFactory.addCommand(BBUHFReaderSetPowerCommand::class.java)
        CommandFactory.addCommand(BBUHFReaderGotTagsCommand::class.java)

//        ResponseFactory.addResponse(BBUHFReaderVersionResponse::class.java)
    }


    private val inventoryCommandHolder = object : BBCommandHandler {
        override fun gotCommand(p0: BBCommand?) {
            Log.d("inventoryCommandHolder", "gotCommand, $p0")
            if (p0 is BBUHFReaderGotTagsCommand) {
                val tag = p0.tags.firstOrNull()
                Log.i("inventoryCommandHolder", "Tag: ${tag?.firstOrNull()}")
                uiThreadHandler.post { eventSink?.success(tag?.firstOrNull()) }
            }
        }

        override fun sentCommand(p0: BBCommand?) { }
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        try {
            when (call.method) {
                "connect" -> {
                    val macAddress = call.argument<String>("macAddress") ?: throw NullPointerException("Mac address not found")
                    Log.i("onMethodCall", "Start connecting to device $macAddress")
                    val device = bluetoothAdapter?.getRemoteDevice(macAddress) ?: throw NullPointerException("Device not found")

                    val uuid: UUID = UUID.fromString("00001101-0000-1000-8000-00805F9B34FB")
                    socket = device.createRfcommSocketToServiceRecord(uuid)

                    inputStream = socket.inputStream
                    outputStream = socket.outputStream

                    socket.connect()
                    val properties = Properties()
                    properties["bb.session.secured"] = "false"
                    communicator = BBDefaultComm(properties, inputStream, outputStream)


                    // Must return a bool
                }
                "disconnect" -> {
                    communicator?.disconnect()
                    socket.inputStream?.close()
                    socket.outputStream?.close()
                    socket.close()

                    // Must return a bool
                }
                "configurePower" -> {
                    val power = call.argument<Int>("power") ?: throw NullPointerException("Power not found")
                    val command = BBUHFReaderSetPowerCommand()
                    command.power = power.toDouble()
                    communicator?.sendCommand(command)

                    // Must return a bool
                }
                "startInventory" -> {
                    communicator?.setCommandHandler(inventoryCommandHolder)
                    communicator?.sendCommand(BBUHFReaderStartCommand())


                    // Must return a bool
                }
                "stopInventory" -> {
                    communicator?.sendCommand(BBUHFReaderStopCommand())


                    // Must return a bool
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
        catch (e : Exception){
            Log.e("onMethodCall", e.message ?: "")
            result.error("-1", e.message ?: "error", null)
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        methodChannel.setMethodCallHandler(null)
        eventChannel.setStreamHandler(null)
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        eventSink = events
    }

    override fun onCancel(arguments: Any?) {
        eventSink = null
    }
}
