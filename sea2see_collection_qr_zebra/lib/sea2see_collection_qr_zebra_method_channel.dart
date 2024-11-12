import 'package:flutter/services.dart';
import 'package:sea2see_collection_qr_zebra/sea2see_collection_qr_zebra_platform_interface.dart';

class MethodChannelSea2seeCollectionQrZebra
    extends Sea2seeCollectionQrZebraPlatform {
  final eventChannel = const EventChannel('sea2see_collection_qr_zebra_stream');

  @override
  Stream<String> get barcodeStream =>
      eventChannel.receiveBroadcastStream().cast<String>();
}
