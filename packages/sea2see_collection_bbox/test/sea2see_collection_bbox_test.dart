// import 'package:flutter_test/flutter_test.dart';
// import 'package:sea2see_collection_bbox/sea2see_collection_bbox.dart';
// import 'package:sea2see_collection_bbox/sea2see_collection_bbox_platform_interface.dart';
// import 'package:sea2see_collection_bbox/sea2see_collection_bbox_method_channel.dart';
// import 'package:plugin_platform_interface/plugin_platform_interface.dart';

// class MockSea2seeCollectionBboxPlatform
//     with MockPlatformInterfaceMixin
//     implements Sea2seeCollectionBboxPlatform {

//   @override
//   Future<String?> getPlatformVersion() => Future.value('42');
// }

// void main() {
//   final Sea2seeCollectionBboxPlatform initialPlatform = Sea2seeCollectionBboxPlatform.instance;

//   test('$MethodChannelSea2seeCollectionBbox is the default instance', () {
//     expect(initialPlatform, isInstanceOf<MethodChannelSea2seeCollectionBbox>());
//   });

//   test('getPlatformVersion', () async {
//     Sea2seeCollectionBbox sea2seeCollectionBboxPlugin = Sea2seeCollectionBbox();
//     MockSea2seeCollectionBboxPlatform fakePlatform = MockSea2seeCollectionBboxPlatform();
//     Sea2seeCollectionBboxPlatform.instance = fakePlatform;

//     expect(await sea2seeCollectionBboxPlugin.getPlatformVersion(), '42');
//   });
// }
