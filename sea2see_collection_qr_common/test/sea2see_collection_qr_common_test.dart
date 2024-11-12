import 'package:flutter_test/flutter_test.dart';
import 'package:sea2see_collection_qr_common/sea2see_collection_qr_common.dart';
import 'package:sea2see_collection_qr_common/sea2see_collection_qr_common_platform_interface.dart';
import 'package:sea2see_collection_qr_common/sea2see_collection_qr_common_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockSea2seeCollectionQrCommonPlatform
    with MockPlatformInterfaceMixin
    implements Sea2seeCollectionQrCommonPlatform {
  @override
  Future<String?> scanQrCode() => Future.value('42');
}

void main() {
  final Sea2seeCollectionQrCommonPlatform initialPlatform =
      Sea2seeCollectionQrCommonPlatform.instance;

  test('$MethodChannelSea2seeCollectionQrCommon is the default instance', () {
    expect(initialPlatform,
        isInstanceOf<MethodChannelSea2seeCollectionQrCommon>());
  });

  test('getPlatformVersion', () async {
    Sea2seeCollectionQrCommon sea2seeCollectionQrCommonPlugin =
        Sea2seeCollectionQrCommon();
    MockSea2seeCollectionQrCommonPlatform fakePlatform =
        MockSea2seeCollectionQrCommonPlatform();
    Sea2seeCollectionQrCommonPlatform.instance = fakePlatform;

    expect(await sea2seeCollectionQrCommonPlugin.scanQrCode(), '42');
  });
}
