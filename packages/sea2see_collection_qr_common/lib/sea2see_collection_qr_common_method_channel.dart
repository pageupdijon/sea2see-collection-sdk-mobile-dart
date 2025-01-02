import 'package:flutter/services.dart';
import 'package:sea2see_collection_qr_common/sea2see_collection_qr_common.dart';
import 'package:sea2see_collection_qr_core/lib.dart';

/// An implementation of [Sea2seeCollectionQrCorePlatform] that uses method channels.
class MethodChannelSea2seeCollectionQrCommon
    implements Sea2seeCollectionQrCommon {
  static MethodChannelSea2seeCollectionQrCommon instance =
      MethodChannelSea2seeCollectionQrCommon();
  final eventChannel =
      const EventChannel('sea2see_collection_qr_common_stream');
  final methodChannel = const MethodChannel('sea2see_collection_qr_common');

  @override
  Future<bool?> scanQrCode() async {
    final isEnabled = await methodChannel.invokeMethod<bool>('scanQrCode');
    return isEnabled;
  }

  @override
  Stream<String> get barcodeStream =>
      eventChannel.receiveBroadcastStream().cast<String>();
}
