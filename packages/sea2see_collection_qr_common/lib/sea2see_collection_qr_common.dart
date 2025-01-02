import 'package:sea2see_collection_qr_common/sea2see_collection_qr_common_method_channel.dart';
import 'package:sea2see_collection_qr_core/lib.dart';

class Sea2seeCollectionQrCommon implements Sea2seeCollectionQrCorePlatform {
  @override
  Future<bool?> scanQrCode() =>
      MethodChannelSea2seeCollectionQrCommon.instance.scanQrCode();

  @override
  Stream<String> get barcodeStream =>
      MethodChannelSea2seeCollectionQrCommon.instance.barcodeStream;
}
