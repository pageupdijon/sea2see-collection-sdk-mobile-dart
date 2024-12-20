library sea2see_collection_qr_core;

abstract class Sea2seeCollectionQrCorePlatform {
  Future<bool?> scanQrCode();

  Stream<String> get barcodeStream;
}
