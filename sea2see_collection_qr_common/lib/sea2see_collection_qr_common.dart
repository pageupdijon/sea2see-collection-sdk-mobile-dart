import 'sea2see_collection_qr_common_platform_interface.dart';

class Sea2seeCollectionQrCommon {
  Future<String?> scanQrCode() {
    return Sea2seeCollectionQrCommonPlatform.instance.scanQrCode();
  }
}
