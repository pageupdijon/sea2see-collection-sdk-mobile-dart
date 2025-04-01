import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'sea2see_collection_bbox_method_channel.dart';

abstract class Sea2seeCollectionBboxPlatform extends PlatformInterface {
  /// Constructs a Sea2seeCollectionSuitcasePlatform.
  Sea2seeCollectionBboxPlatform() : super(token: _token);

  static final Object _token = Object();

  static Sea2seeCollectionBboxPlatform _instance =
      MethodChannelSea2seeCollectionBbox();

  /// The default instance of [Sea2seeCollectionSuitcasePlatform] to use.
  ///
  /// Defaults to [MethodChannelSea2seeCollectionSuitcase].
  static Sea2seeCollectionBboxPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [Sea2seeCollectionSuitcasePlatform] when
  /// they register themselves.
  static set instance(Sea2seeCollectionBboxPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<bool?> configurePower(int power) {
    throw UnimplementedError('configurePower() has not been implemented.');
  }

  Future<bool?> connect(String connectionType) {
    throw UnimplementedError('connect() has not been implemented.');
  }

  Future<bool?> disconnect() {
    throw UnimplementedError('disconnect() has not been implemented.');
  }

  Stream<String> get epcStream =>
      throw UnimplementedError('epcStream has not been implemented.');

  Future<bool?> startInventory() {
    throw UnimplementedError('startInventory() has not been implemented.');
  }

  Future<bool?> stopInventory() {
    throw UnimplementedError('stopInventory() has not been implemented.');
  }

  Future<bool?> isUhfConnected() {
    throw UnimplementedError('isUhfConnected() has not been implemented.');
  }
}
