package com.example.sea2see_collection_zebra

import android.content.Context
import com.zebra.rfid.api3.ENUM_TRANSPORT
import com.zebra.rfid.api3.RFIDReader
import com.zebra.rfid.api3.Readers
import com.zebra.rfid.api3.SESSION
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

/** Sea2seeCollectionPlugin */
class Sea2seeCollectionZebraPlugin : FlutterPlugin, MethodCallHandler, StreamHandler {

    private lateinit var context: Context
    private lateinit var channel: MethodChannel
    private lateinit var eventChannel: EventChannel
    private var reader: RFIDReader? = null
    private var eventSink: EventChannel.EventSink? = null
    private val scope = CoroutineScope(Dispatchers.Main)

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "sea2see_collection_zebra")
        eventChannel =
            EventChannel(flutterPluginBinding.binaryMessenger, "sea2see_collection_zebra_stream")
        channel.setMethodCallHandler(this)
        eventChannel.setStreamHandler(this)
        context = flutterPluginBinding.applicationContext
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        println("Method called: ${call.method}") // Add this debug line
        when (call.method) {
            "connect" -> {
                try {
                    val connectionType = call.argument<String>("connectionType")
                    println("Connection type: $connectionType") // Add this debug line
                    if (connectionType != null) {
                        val connected = connect(ENUM_TRANSPORT.valueOf(connectionType))
                        result.success(connected)
                    } else {
                        result.error("INVALID_ARGUMENT", "Connection type is required", null)
                    }
                } catch (e: Exception) {
                    e.printStackTrace()
                }
            }

            "disconnect" -> {
                val disconnected = disconnect()
                result.success(disconnected)
            }

            "startInventory" -> {
                try {
                    println("Starting inventory")
                    result.success(startInventory())
                } catch (e: Exception) {
                    result.success(false)
                    e.printStackTrace()
                }
            }

            "stopInventory" -> {
                val stopped = stopInventory()
                result.success(stopped)
            }

            "configurePower" -> {
                val power = call.argument<Int>("power")
                if (power != null) {
                    val configured = configurePower(power)
                    result.success(configured)
                } else {
                    result.error("INVALID_ARGUMENT", "Power level is required", null)
                }
            }

            else -> {
                result.notImplemented()
            }
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    private fun connect(connectionType: ENUM_TRANSPORT): Boolean {
        try {
            val readers = Readers(context, connectionType)
            print(readers.toString())
            val availableReaders = readers.GetAvailableRFIDReaderList()
            print(availableReaders.toString())

            if (availableReaders.isNotEmpty()) {
                reader = availableReaders.first().rfidReader
                if (!reader!!.isConnected) {
                    reader!!.connect()
                    println("registering event listener")
                    configureReader(300)
                    return true
                }
            }
            return false
        } catch (e: Exception) {
            e.printStackTrace()
            return false
        }
    }

    private fun disconnect(): Boolean {
        return try {
            reader?.let {
                if (it.isConnected) {
                    it.disconnect()
                }
                reader = null
                true
            } ?: false
        } catch (e: Exception) {
            e.printStackTrace()
            false
        }
    }

    private fun startInventory(): Boolean {
        return try {
            if (reader == null) {
                return false
            }
            return reader!!.let {
                if (it.isConnected) {
                    println("Inventory performing")
                    it.Actions.Inventory.perform()
                    true
                } else
                    false
            }
        } catch (e: Exception) {
            e.printStackTrace()
            false
        }
    }

    private fun stopInventory(): Boolean {
        return try {
            reader?.let {
                if (it.isConnected) {
                    it.Actions.Inventory.stop()
                    true
                } else false
            } ?: false
        } catch (e: Exception) {
            e.printStackTrace()
            false
        }
    }

    private fun configurePower(power: Int): Boolean {
        return try {
            reader?.let {
                if (it.isConnected) {
                    val antennaRfConfig = it.Config.Antennas.getAntennaRfConfig(1)
                    antennaRfConfig.setrfModeTableIndex(0)
                    antennaRfConfig.tari = 0
                    antennaRfConfig.transmitPowerIndex = power
                    it.Config.Antennas.setAntennaRfConfig(1, antennaRfConfig)
                    true
                } else false
            } ?: false
        } catch (e: Exception) {
            e.printStackTrace()
            false
        }
    }

    private fun configureReader(power: Int) {
        reader!!.Events.addEventsListener(
            RfidEventsHandler(reader!!) { epc ->
                if (eventSink != null) {
                    try {
                        scope.launch {
                            eventSink?.success(epc)
                        }
                    } catch (e: Exception) {
                        e.printStackTrace()
                    }
                }
            },
        )
        reader!!.Events.setTagReadEvent(true);
        reader!!.Events.setAttachTagDataWithReadEvent(false);
        val singulationControl = reader!!.Config.Antennas.getSingulationControl(1)
        singulationControl.session = SESSION.SESSION_S2
        reader!!.Config.Antennas.setSingulationControl(1, singulationControl)
        println("Configuring power")
        configurePower(power);
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        eventSink = events
    }

    override fun onCancel(arguments: Any?) {

    }
}
