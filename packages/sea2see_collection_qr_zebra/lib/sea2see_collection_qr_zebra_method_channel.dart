import 'package:flutter/services.dart';
import 'package:sea2see_collection_qr_zebra/sea2see_collection_qr_zebra.dart';

class MethodChannelSea2seeCollectionQrZebra
    implements Sea2seeCollectionQrZebra {
  static MethodChannelSea2seeCollectionQrZebra instance =
      MethodChannelSea2seeCollectionQrZebra();
  final eventChannel = const EventChannel('sea2see_collection_qr_zebra_stream');
  final methodChannel = const MethodChannel('sea2see_collection_qr_zebra');

  @override
  Future<bool?> scanQrCode() async {
    final isEnabled = await methodChannel.invokeMethod<bool>('scanQrCode');
    return isEnabled;
  }

  @override
  Stream<String> get barcodeStream =>
      eventChannel.receiveBroadcastStream().cast<String>();
}
