package com.sea2see.sea2see_collection_bbox

import android.Manifest
import android.annotation.SuppressLint
import androidx.annotation.NonNull

import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothManager
import android.bluetooth.BluetoothSocket
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.util.Log
import androidx.core.content.ContextCompat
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
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import java.io.InputStream
import java.io.OutputStream
import java.util.Properties
import java.util.UUID

/** Sea2seeCollectionBboxPlugin */
class Sea2seeCollectionBboxPlugin : FlutterPlugin, MethodCallHandler, StreamHandler {
    /// The MethodChannel that will the communication between Flutter and native Android
    ///
    /// This local reference serves to register the plugin with the Flutter Engine and unregister it
    /// when the Flutter Engine is detached from the Activity
    private lateinit var methodChannel: MethodChannel
    private lateinit var eventChannel: EventChannel
    private var eventSink: EventChannel.EventSink? = null
    private val mainDispatcher = CoroutineScope(Dispatchers.Main)

    private lateinit var context: Context
    private lateinit var socket: BluetoothSocket

    private val bluetoothManager: BluetoothManager? by lazy { context.getSystemService(Context.BLUETOOTH_SERVICE) as BluetoothManager }
    private val bluetoothAdapter: BluetoothAdapter? by lazy { bluetoothManager?.adapter }

    private var inputStream: InputStream? = null
    private var outputStream: OutputStream? = null

    private var communicator: BBDefaultComm? = null

    private val _discoveredDevices = MutableStateFlow<List<BluetoothDevice>>(emptyList())
    val discoveredDevices: StateFlow<List<BluetoothDevice>>
        get() = _discoveredDevices

    private val _pairedDevices = MutableStateFlow<List<BluetoothDevice>>(emptyList())
    val pairedDevices: StateFlow<List<BluetoothDevice>>
        get() = _pairedDevices

    private var isReceiverRegistered = false

    private val foundDeviceReceiver = FoundDeviceReceiver {
        try {
            _discoveredDevices.update { devices ->
                devices + it
            }
        } catch (e: SecurityException) {
            Log.e("BluetoothService", "Error while adding device to discovered devices: ", e)
        }
    }

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        context = flutterPluginBinding.applicationContext

        methodChannel =
            MethodChannel(flutterPluginBinding.binaryMessenger, "sea2see_collection_bbox")
        methodChannel.setMethodCallHandler(this)


        eventChannel =
            EventChannel(flutterPluginBinding.binaryMessenger, "sea2see_collection_bbox_stream")
        eventChannel.setStreamHandler(this)

        val discoveredDevicesEventChannel =
            EventChannel(flutterPluginBinding.binaryMessenger, "bluetooth_scan")
        discoveredDevicesEventChannel.setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                scan()

                mainDispatcher.launch {
                    discoveredDevices.collect { devices ->
                        val deviceMap = mapOf(
                            "devices" to devices.map { device ->
                                mapOf(
                                    "name" to (device.name ?: "Unknown"),
                                    "address" to device.address
                                )
                            }
                        )
                        events?.success(deviceMap)
                    }
                }
            }

            override fun onCancel(arguments: Any?) {
                stopScan()
                release()
            }
        })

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

        override fun sentCommand(p0: BBCommand?) {}
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        try {
            when (call.method) {
                "connect" -> {
                    val macAddress = call.argument<String>("macAddress")
                        ?: throw NullPointerException("Mac address not found")
                    println("Mac address: $macAddress")
                    val response = connect(macAddress)
                    result.success(response)
                }

                "disconnect" -> {
                    val response = disconnect()
                    result.success(response)
                }

                "configurePower" -> {
                    val power =
                        call.argument<Int>("power") ?: throw NullPointerException("Power not found")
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
        } catch (e: Exception) {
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

    private fun disconnect(): Boolean {
        try {
            communicator?.disconnect()
            socket.inputStream?.close()
            socket.outputStream?.close()
            socket.close()

            return true
        } catch (e: Exception) {
            Log.e("disconnect", e.message ?: "")
            return false
        }
    }

    private fun configurePower(power: Int): Boolean {
        try {
            val command = BBUHFReaderSetPowerCommand()
            command.power = power.toDouble()
            communicator?.sendCommand(command)
            return true
        } catch (e: Exception) {
            Log.e("configurePower", e.message ?: "")
            return false
        }
    }

    private fun connect(macAddress: String): Boolean {
        try {
            Log.i("onMethodCall", "Start connecting to device $macAddress")
            val device = bluetoothAdapter?.getRemoteDevice(macAddress)
                ?: throw NullPointerException("Device not found")

            val uuid: UUID = UUID.fromString("00001101-0000-1000-8000-00805F9B34FB")
            socket = device.createRfcommSocketToServiceRecord(uuid)

            inputStream = socket.inputStream
            outputStream = socket.outputStream

            socket.connect()
            val properties = Properties()
            properties["bb.session.secured"] = "false"
            communicator = BBDefaultComm(properties, inputStream, outputStream)

            return true
        } catch (e: Exception) {
            Log.e("connect", e.message ?: "")
            return false
        }
    }

    private fun startInventory(): Boolean {
        try {
            communicator?.setCommandHandler(inventoryCommandHandler)
            communicator?.sendCommand(BBUHFReaderStartCommand())
            return true
        } catch (e: Exception) {
            Log.e("startInventory", e.message ?: "")
            return false
        }
    }

    private fun stopInventory(): Boolean {
        try {
            communicator?.sendCommand(BBUHFReaderStopCommand())
            return true
        } catch (e: Exception) {
            Log.e("stopInventory", e.message ?: "")
            return false
        }
    }

    /**
     * Checks if the app has the required permission.
     *
     * @param permission The permission to check.
     * @return True if the app has the permission, false otherwise.
     */
    private fun hasPermission(permission: String): Boolean {
        return ContextCompat.checkSelfPermission(
            context,
            permission
        ) == PackageManager.PERMISSION_GRANTED
    }

    private fun updatePairedDevices() {
        try {
            bluetoothAdapter?.bondedDevices?.forEach { device ->
                _pairedDevices.update { devices ->
                    devices + device
                }
            }
        } catch (e: SecurityException) {
            Log.e("UhfService", "Error while fetching paired devices: ", e)
        }
    }

    /**
     * Stops the Bluetooth scan.
     */
    private fun stopScan() {
        if (!hasPermission(Manifest.permission.BLUETOOTH_SCAN)) {
            return
        }
        try {
            bluetoothAdapter?.cancelDiscovery()
        } catch (e: SecurityException) {
            Log.e("UhfService", "Error while cancelling discovery: ", e)
        }
    }

    /**
     * Scans for Bluetooth devices.
     */
    @SuppressLint("MissingPermission")
    private fun scan() {
        if (!hasPermission(Manifest.permission.BLUETOOTH_SCAN)) {
            Log.w("BluetoothService", "Missing permission: BLUETOOTH_SCAN")
            return
        }

        if (bluetoothAdapter?.isDiscovering == true) {
            stopScan()
        }

        if (_discoveredDevices.value.isNotEmpty()) {
            _discoveredDevices.value = emptyList()
        }

        if (!isReceiverRegistered) {
            context.registerReceiver(
                foundDeviceReceiver,
                IntentFilter(BluetoothDevice.ACTION_FOUND)
            )
            isReceiverRegistered = true
        }

        updatePairedDevices()

        bluetoothAdapter?.startDiscovery()
    }

    fun release() {
        if (isReceiverRegistered) {
            context.unregisterReceiver(foundDeviceReceiver)
            isReceiverRegistered = false
        }
    }
}

class FoundDeviceReceiver(
    private val onDeviceFound: (device: BluetoothDevice) -> Unit
) : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            BluetoothDevice.ACTION_FOUND -> {
                val device: BluetoothDevice? =
                    intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE)
                device?.let {
                    onDeviceFound(it)
                }
            }
        }
    }
}