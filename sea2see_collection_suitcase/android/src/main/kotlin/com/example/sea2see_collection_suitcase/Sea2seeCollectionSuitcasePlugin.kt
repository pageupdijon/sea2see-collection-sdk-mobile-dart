package com.example.sea2see_collection_suitcase

import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothManager
import android.bluetooth.BluetoothSocket
import android.content.Context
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
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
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
    private val mainDispatcher = CoroutineScope(Dispatchers.Main)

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
//        CommandFactory.addCommand(BBUHFReaderSetPowerCommand::class.java)
        CommandFactory.addCommand(BBUHFReaderGotTagsCommand::class.java)

//        ResponseFactory.addResponse(BBUHFReaderVersionResponse::class.java)
    }


    private val inventoryCommandHandler = object : BBCommandHandler {
        override fun gotCommand(p0: BBCommand?) {
            Log.d("inventoryCommandHolder", "gotCommand, $p0")
            if (p0 is BBUHFReaderGotTagsCommand) {
                p0.tags.map {
                    Log.i("inventoryCommandHolder", "Tag: ${it.firstOrNull()}")
                    it.firstOrNull()?.let { mainDispatcher.launch { eventSink?.success(it) } }
                }
            }
        }

        override fun sentCommand(p0: BBCommand?) { }
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        try {
            when (call.method) {
                "connect" -> {
                    val macAddress = call.argument<String>("macAddress") ?: throw NullPointerException("Mac address not found")
                    val response = connect(macAddress)
                    result.success(response)
                }
                "disconnect" -> {
                    val response = disconnect()
                    result.success(response)
                }
                "configurePower" -> {
                    val power = call.argument<Int>("power") ?: throw NullPointerException("Power not found")
                    val response = configurePower(power)
                    result.success(response)
                }
                "startInventory" -> {
                    val response = startInventory()
                    result.success(response)
                }
                "stopInventory" -> {
                    val response = stopInventory()
                    result.success(response)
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

    private fun disconnect() : Boolean{
        try {
            communicator?.disconnect()
            socket.inputStream?.close()
            socket.outputStream?.close()
            socket.close()

            return true
        }
        catch (e : Exception){
            Log.e("disconnect", e.message ?: "")
            return false
        }
    }

    private fun configurePower(power : Int) : Boolean {
        try {
            val command = BBUHFReaderSetPowerCommand()
            command.power = power.toDouble()
            communicator?.sendCommand(command)
            return true
        }
        catch (e : Exception){
            Log.e("configurePower", e.message ?: "")
            return false
        }
    }

    private fun connect(macAddress : String) : Boolean {
        try {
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

            return true
        }
        catch (e : Exception){
            Log.e("connect", e.message ?: "")
            return false
        }
    }

    private fun startInventory() : Boolean {
        try {
            communicator?.setCommandHandler(inventoryCommandHandler)
            communicator?.sendCommand(BBUHFReaderStartCommand())
            return true
        }
        catch (e : Exception){
            Log.e("startInventory", e.message ?: "")
            return false
        }
    }

    private fun stopInventory() : Boolean {
        try {
            communicator?.sendCommand(BBUHFReaderStopCommand())
            return true
        }
        catch (e : Exception){
            Log.e("stopInventory", e.message ?: "")
            return false
        }
    }
}
