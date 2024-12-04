import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'sea2see_collection_suitcase_method_channel.dart';

abstract class Sea2seeCollectionSuitcasePlatform extends PlatformInterface {
  /// Constructs a Sea2seeCollectionSuitcasePlatform.
  Sea2seeCollectionSuitcasePlatform() : super(token: _token);

  static final Object _token = Object();

  static Sea2seeCollectionSuitcasePlatform _instance = MethodChannelSea2seeCollectionSuitcase();

  /// The default instance of [Sea2seeCollectionSuitcasePlatform] to use.
  ///
  /// Defaults to [MethodChannelSea2seeCollectionSuitcase].
  static Sea2seeCollectionSuitcasePlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [Sea2seeCollectionSuitcasePlatform] when
  /// they register themselves.
  static set instance(Sea2seeCollectionSuitcasePlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }
}
