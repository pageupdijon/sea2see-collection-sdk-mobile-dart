import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'sea2see_collection_suitcase_platform_interface.dart';

/// An implementation of [Sea2seeCollectionSuitcasePlatform] that uses method channels.
class MethodChannelSea2seeCollectionSuitcase extends Sea2seeCollectionSuitcasePlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('sea2see_collection_suitcase');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>('getPlatformVersion');
    return version;
  }
}
