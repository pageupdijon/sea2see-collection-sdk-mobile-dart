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

  @override
  Future<bool?> configurePower(int power) {
    // TODO: implement configurePower
    throw UnimplementedError();
  }

  @override
  Future<bool?> connect(String connectionType) {
    // TODO: implement connect
    throw UnimplementedError();
  }

  @override
  Future<bool?> disconnect() {
    // TODO: implement disconnect
    throw UnimplementedError();
  }

  @override
  // TODO: implement epcStream
  Stream<String> get epcStream => throw UnimplementedError();

  @override
  Future<bool?> startInventory() {
    // TODO: implement startInventory
    throw UnimplementedError();
  }

  @override
  Future<bool?> stopInventory() {
    // TODO: implement stopInventory
    throw UnimplementedError();
  }
}

void main() {
  final Sea2seeCollectionSuitcasePlatform initialPlatform =
      Sea2seeCollectionSuitcasePlatform.instance;

  test('$MethodChannelSea2seeCollectionSuitcase is the default instance', () {
    expect(initialPlatform,
        isInstanceOf<MethodChannelSea2seeCollectionSuitcase>());
  });

  test('getPlatformVersion', () async {
    Sea2seeCollectionSuitcase sea2seeCollectionSuitcasePlugin =
        Sea2seeCollectionSuitcase();
    MockSea2seeCollectionSuitcasePlatform fakePlatform =
        MockSea2seeCollectionSuitcasePlatform();
    Sea2seeCollectionSuitcasePlatform.instance = fakePlatform;
  });
}
