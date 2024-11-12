import 'package:flutter_test/flutter_test.dart';
import 'package:sea2see_collection_qr_zebra/sea2see_collection_qr_zebra.dart';
import 'package:sea2see_collection_qr_zebra/sea2see_collection_qr_zebra_platform_interface.dart';
import 'package:sea2see_collection_qr_zebra/sea2see_collection_qr_zebra_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockSea2seeCollectionQrZebraPlatform
    with MockPlatformInterfaceMixin
    implements Sea2seeCollectionQrZebraPlatform {

  @override
  Future<String?> getPlatformVersion() => Future.value('42');
}

void main() {
  final Sea2seeCollectionQrZebraPlatform initialPlatform = Sea2seeCollectionQrZebraPlatform.instance;

  test('$MethodChannelSea2seeCollectionQrZebra is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelSea2seeCollectionQrZebra>());
  });

  test('getPlatformVersion', () async {
    Sea2seeCollectionQrZebra sea2seeCollectionQrZebraPlugin = Sea2seeCollectionQrZebra();
    MockSea2seeCollectionQrZebraPlatform fakePlatform = MockSea2seeCollectionQrZebraPlatform();
    Sea2seeCollectionQrZebraPlatform.instance = fakePlatform;

    expect(await sea2seeCollectionQrZebraPlugin.getPlatformVersion(), '42');
  });
}
