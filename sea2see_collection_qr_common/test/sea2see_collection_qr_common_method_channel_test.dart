import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sea2see_collection_qr_common/sea2see_collection_qr_common_method_channel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  MethodChannelSea2seeCollectionQrCommon platform =
      MethodChannelSea2seeCollectionQrCommon();
  const MethodChannel channel = MethodChannel('sea2see_collection_qr_common');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      channel,
      (MethodCall methodCall) async {
        return '42';
      },
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('scanQrCode', () async {
    expect(await platform.scanQrCode(), '42');
  });
}
