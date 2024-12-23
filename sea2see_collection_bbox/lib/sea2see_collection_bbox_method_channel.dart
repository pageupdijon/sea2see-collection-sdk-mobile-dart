import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'sea2see_collection_bbox_platform_interface.dart';

/// An implementation of [Sea2seeCollectionBboxPlatform] that uses method channels.
class MethodChannelSea2seeCollectionBbox extends Sea2seeCollectionBboxPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('sea2see_collection_bbox');
  final eventChannel = const EventChannel('sea2see_collection_bbox_stream');

  @override
  Future<bool?> connect(String connectionType) {
    final connected = methodChannel
        .invokeMethod<bool>('connect', {"macAddress": connectionType});
    return connected;
  }

  @override
  Future<bool?> disconnect() {
    final disconnected = methodChannel.invokeMethod<bool>('disconnect');
    return disconnected;
  }

  @override
  Future<bool?> configurePower(int power) async {
    final configured = await methodChannel
        .invokeMethod<bool>('configurePower', {"power": power});
    return configured;
  }

  @override
  Future<bool?> startInventory() {
    final started = methodChannel.invokeMethod<bool>('startInventory');
    return started;
  }

  @override
  Future<bool?> stopInventory() {
    final stopped = methodChannel.invokeMethod<bool>('stopInventory');
    return stopped;
  }

  @override
  Stream<String> get epcStream =>
      eventChannel.receiveBroadcastStream().cast<String>();
}
