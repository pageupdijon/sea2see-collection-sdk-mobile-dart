import 'package:sea2see_collection_qr_zebra/sea2see_collection_qr_zebra_platform_interface.dart';

class Sea2seeCollectionQrZebra {
  Stream<String> get barcodeStream =>
      Sea2seeCollectionQrZebraPlatform.instance.barcodeStream;
}
