
import 'sea2see_collection_suitcase_platform_interface.dart';

class Sea2seeCollectionSuitcase {
  Future<String?> getPlatformVersion() {
    return Sea2seeCollectionSuitcasePlatform.instance.getPlatformVersion();
  }
}
