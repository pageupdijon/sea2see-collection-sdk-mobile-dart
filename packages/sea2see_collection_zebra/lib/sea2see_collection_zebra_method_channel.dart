import 'package:flutter/services.dart';
import 'package:sea2see_collection_core/sea2see_collection_core.dart';
import 'dart:async';

class MethodChannelSea2seeCollectionZebra
    extends Sea2seeCollectionCorePlatform {
  static MethodChannelSea2seeCollectionZebra instance =
      MethodChannelSea2seeCollectionZebra();

  final methodChannel = const MethodChannel('sea2see_collection_zebra');
  final eventChannel = const EventChannel('sea2see_collection_zebra_stream');

  @override
  Future<bool?> connect(String connectionType) async {
    print("Nooooon");
    final bool? result = await methodChannel.invokeMethod<bool>(
      'connect',
      {'connectionType': connectionType},
    );
    return result;
  }

  @override
  Future<bool?> disconnect() async {
    final bool? result = await methodChannel.invokeMethod<bool>('disconnect');
    return result;
  }

  @override
  Future<bool?> startInventory() async {
    final bool? result =
        await methodChannel.invokeMethod<bool>('startInventory');
    return result;
  }

  @override
  Future<bool?> stopInventory() async {
    final bool? result =
        await methodChannel.invokeMethod<bool>('stopInventory');
    return result;
  }

  @override
  Future<bool?> configurePower(int power) async {
    final bool? result = await methodChannel.invokeMethod<bool>(
      'configurePower',
      {'power': power},
    );
    return result;
  }

  @override
  Stream<String> get epcStream =>
      eventChannel.receiveBroadcastStream().cast<String>();
}
