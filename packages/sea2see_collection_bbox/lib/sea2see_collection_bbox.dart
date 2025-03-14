import 'sea2see_collection_bbox_platform_interface.dart';
import 'package:sea2see_collection_core/sea2see_collection_core.dart';

class Sea2seeCollectionBbox extends Sea2seeCollectionCorePlatform {
  @override
  Future<bool?> configurePower(int power) {
    return Sea2seeCollectionBboxPlatform.instance.configurePower(power);
  }

  @override
  Future<bool?> connect(String connectionType) {
    return Sea2seeCollectionBboxPlatform.instance.connect(connectionType);
  }

  @override
  Future<bool?> disconnect() {
    return Sea2seeCollectionBboxPlatform.instance.disconnect();
  }

  @override
  Stream<String> get epcStream =>
      Sea2seeCollectionBboxPlatform.instance.epcStream;

  @override
  Future<bool?> startInventory() {
    return Sea2seeCollectionBboxPlatform.instance.startInventory();
  }

  @override
  Future<bool?> stopInventory() {
    return Sea2seeCollectionBboxPlatform.instance.stopInventory();
  }
  
  Future<bool?> isUhfConnected() {
    return Sea2seeCollectionBboxPlatform.instance.isUhfConnected();
  }
}
