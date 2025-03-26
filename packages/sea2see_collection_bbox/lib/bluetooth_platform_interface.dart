import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'bluetooth_method_channel.dart';
import 'models/bluetooth_device.dart';

abstract class BluetoothPlatformInterface extends PlatformInterface {
  BluetoothPlatformInterface() : super(token: _token);

  static final Object _token = Object();

  static BluetoothPlatformInterface _instance = BluetoothMethodChannel();

  static BluetoothPlatformInterface get instance => _instance;

  static set instance(BluetoothPlatformInterface instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Stream<Map<String, List<BluetoothDevice>>> getDiscoveredDevices() {
    throw UnimplementedError('getDiscoveredDevices() has not been implemented.');
  }
}