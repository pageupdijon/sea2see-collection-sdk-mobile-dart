import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'sea2see_collection_qr_common_platform_interface.dart';

/// An implementation of [Sea2seeCollectionQrCommonPlatform] that uses method channels.
class MethodChannelSea2seeCollectionQrCommon
    extends Sea2seeCollectionQrCommonPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('sea2see_collection_qr_common');

  @override
  Future<String?> scanQrCode() async {
    final version = await methodChannel.invokeMethod<String>('scanQrCode');
    return version;
  }
}
