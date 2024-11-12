import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'sea2see_collection_qr_common_method_channel.dart';

abstract class Sea2seeCollectionQrCommonPlatform extends PlatformInterface {
  /// Constructs a Sea2seeCollectionQrCommonPlatform.
  Sea2seeCollectionQrCommonPlatform() : super(token: _token);

  static final Object _token = Object();

  static Sea2seeCollectionQrCommonPlatform _instance =
      MethodChannelSea2seeCollectionQrCommon();

  /// The default instance of [Sea2seeCollectionQrCommonPlatform] to use.
  ///
  /// Defaults to [MethodChannelSea2seeCollectionQrCommon].
  static Sea2seeCollectionQrCommonPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [Sea2seeCollectionQrCommonPlatform] when
  /// they register themselves.
  static set instance(Sea2seeCollectionQrCommonPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> scanQrCode() {
    throw UnimplementedError('scanQrCode() has not been implemented.');
  }
}
