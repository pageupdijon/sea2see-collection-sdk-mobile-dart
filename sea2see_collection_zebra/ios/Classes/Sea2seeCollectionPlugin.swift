import Flutter
import UIKit

public class Sea2seeCollectionPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "sea2see_collection_zebra", binaryMessenger: registrar.messenger())
    let event = FlutterMethodChannel(name: "sea2see_collection_zebra_stream", binaryMessenger: registrar.messenger())
    let instance = Sea2seeCollectionPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getPlatformVersion":
      result("iOS " + UIDevice.current.systemVersion)
    default:
      result(FlutterMethodNotImplemented)
    }
  }
}
