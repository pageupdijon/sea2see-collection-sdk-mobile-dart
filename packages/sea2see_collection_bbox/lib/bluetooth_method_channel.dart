import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'bluetooth_platform_interface.dart';
import 'models/bluetooth_device.dart';

class BluetoothMethodChannel extends BluetoothPlatformInterface {
  @visibleForTesting
  final eventChannel = const EventChannel('bluetooth_scan');

  @override
  Stream<Map<String, List<BluetoothDevice>>> getDiscoveredDevices() {
    return eventChannel.receiveBroadcastStream().map((data) {
      final Map<String, dynamic> rawMap = Map<String, dynamic>.from(data);
      final List<dynamic> rawDevices = rawMap['devices'] ?? [];
      final devices = rawDevices.map((device) {
        final Map<String, dynamic> deviceMap =
            Map<String, dynamic>.from(device);
        return BluetoothDevice(
          name: deviceMap['name'],
          address: deviceMap['address'],
        );
      }).toList();
      
      return {'devices': devices};
    }).cast<Map<String, List<BluetoothDevice>>>();
  }
}
