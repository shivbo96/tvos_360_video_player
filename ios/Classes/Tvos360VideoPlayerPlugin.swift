import Flutter
import UIKit

public class Tvos360VideoPlayerPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let factory = Tvos360VideoPlayerFactory(messenger: registrar.messenger())
    registrar.register(factory, withId: "tvos_360_video_player_view")
    
    let instance = Tvos360VideoPlayerPlugin()
    let channel = FlutterMethodChannel(name: "tvos_360_video_player", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    result("tvOS " + UIDevice.current.systemVersion)
  }
}
