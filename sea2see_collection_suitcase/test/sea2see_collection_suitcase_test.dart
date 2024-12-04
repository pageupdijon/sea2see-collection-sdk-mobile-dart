import 'package:flutter_test/flutter_test.dart';
import 'package:sea2see_collection_suitcase/sea2see_collection_suitcase.dart';
import 'package:sea2see_collection_suitcase/sea2see_collection_suitcase_platform_interface.dart';
import 'package:sea2see_collection_suitcase/sea2see_collection_suitcase_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockSea2seeCollectionSuitcasePlatform
    with MockPlatformInterfaceMixin
    implements Sea2seeCollectionSuitcasePlatform {

  @override
  Future<String?> getPlatformVersion() => Future.value('42');
}

void main() {
  final Sea2seeCollectionSuitcasePlatform initialPlatform = Sea2seeCollectionSuitcasePlatform.instance;

  test('$MethodChannelSea2seeCollectionSuitcase is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelSea2seeCollectionSuitcase>());
  });

  test('getPlatformVersion', () async {
    Sea2seeCollectionSuitcase sea2seeCollectionSuitcasePlugin = Sea2seeCollectionSuitcase();
    MockSea2seeCollectionSuitcasePlatform fakePlatform = MockSea2seeCollectionSuitcasePlatform();
    Sea2seeCollectionSuitcasePlatform.instance = fakePlatform;

    expect(await sea2seeCollectionSuitcasePlugin.getPlatformVersion(), '42');
  });
}
