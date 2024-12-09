import 'sea2see_collection_suitcase_platform_interface.dart';
import 'package:sea2see_collection_core/sea2see_collection_core.dart';

class Sea2seeCollectionSuitcase extends Sea2seeCollectionCorePlatform {
  Future<String?> getPlatformVersion() {
    return Sea2seeCollectionSuitcasePlatform.instance.getPlatformVersion();
  }

  @override
  Future<bool?> configurePower(int power) {
    return Sea2seeCollectionSuitcasePlatform.instance.configurePower(power);
  }

  @override
  Future<bool?> connect(String connectionType) {
    return Sea2seeCollectionSuitcasePlatform.instance.connect(connectionType);
  }

  @override
  Future<bool?> disconnect() {
    return Sea2seeCollectionSuitcasePlatform.instance.disconnect();
  }

  @override
  Stream<String> get epcStream =>
      Sea2seeCollectionSuitcasePlatform.instance.epcStream;

  @override
  Future<bool?> startInventory() {
    return Sea2seeCollectionSuitcasePlatform.instance.startInventory();
  }

  @override
  Future<bool?> stopInventory() {
    return Sea2seeCollectionSuitcasePlatform.instance.stopInventory();
  }
}
