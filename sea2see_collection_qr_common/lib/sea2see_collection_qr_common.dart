import 'sea2see_collection_qr_common_platform_interface.dart';

class Sea2seeCollectionQrCommon {
  Future<String?> scanQrCode() async {
    final result =
        await Sea2seeCollectionQrCommonPlatform.instance.scanQrCode();
    if (result == 'Canceled') {
      throw Exception('Reading canceled');
    }
    return result;
  }
}
