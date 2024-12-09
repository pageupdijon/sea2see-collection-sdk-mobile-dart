import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'sea2see_collection_suitcase_platform_interface.dart';

/// An implementation of [Sea2seeCollectionSuitcasePlatform] that uses method channels.
class MethodChannelSea2seeCollectionSuitcase
    extends Sea2seeCollectionSuitcasePlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('sea2see_collection_suitcase');

  @override
  Future<String?> getPlatformVersion() async {
    final version =
        await methodChannel.invokeMethod<String>('getPlatformVersion');
    return version;
  }

  @override
  Future<bool?> configurePower(int power) async {
    final configured = await methodChannel.invokeMethod<bool>('configurePower');
    return configured;
  }

  @override
  Future<bool?> connect(String connectionType) {
    final connected = methodChannel.invokeMethod<bool>('connect');
    return connected;
  }

  @override
  Future<bool?> disconnect() {
    final disconnected = methodChannel.invokeMethod<bool>('disconnect');
    return disconnected;
  }

  @override
  Stream<String> get epcStream => throw UnimplementedError();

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
}
