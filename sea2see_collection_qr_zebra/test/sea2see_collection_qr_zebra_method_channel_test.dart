import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sea2see_collection_qr_zebra/sea2see_collection_qr_zebra_method_channel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  MethodChannelSea2seeCollectionQrZebra platform = MethodChannelSea2seeCollectionQrZebra();
  const MethodChannel channel = MethodChannel('sea2see_collection_qr_zebra');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (MethodCall methodCall) async {
        return '42';
      },
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
  });

  test('getPlatformVersion', () async {
    expect(await platform.getPlatformVersion(), '42');
  });
}
