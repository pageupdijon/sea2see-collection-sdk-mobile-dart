import 'package:sea2see_collection_qr_core/lib.dart';
import 'package:sea2see_collection_qr_zebra/sea2see_collection_qr_zebra_method_channel.dart';

class Sea2seeCollectionQrZebra implements Sea2seeCollectionQrCorePlatform {
  @override
  Future<bool?> scanQrCode() =>
      MethodChannelSea2seeCollectionQrZebra.instance.scanQrCode();

  @override
  Stream<String> get barcodeStream =>
      MethodChannelSea2seeCollectionQrZebra.instance.barcodeStream;
}
