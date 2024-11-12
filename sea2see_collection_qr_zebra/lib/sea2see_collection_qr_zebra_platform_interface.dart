import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:sea2see_collection_qr_zebra/sea2see_collection_qr_zebra_method_channel.dart';

abstract class Sea2seeCollectionQrZebraPlatform extends PlatformInterface {
  Sea2seeCollectionQrZebraPlatform() : super(token: _token);

  static final Object _token = Object();
  static Sea2seeCollectionQrZebraPlatform _instance =
      MethodChannelSea2seeCollectionQrZebra();
  static Sea2seeCollectionQrZebraPlatform get instance => _instance;

  static set instance(Sea2seeCollectionQrZebraPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Stream<String> get barcodeStream;
}
