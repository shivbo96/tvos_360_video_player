import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'tvos_360_video_player_method_channel.dart';

abstract class Tvos360VideoPlayerPlatform extends PlatformInterface {
  /// Constructs a Tvos360VideoPlayerPlatform.
  Tvos360VideoPlayerPlatform() : super(token: _token);

  static final Object _token = Object();

  static Tvos360VideoPlayerPlatform _instance = MethodChannelTvos360VideoPlayer();

  /// The default instance of [Tvos360VideoPlayerPlatform] to use.
  ///
  /// Defaults to [MethodChannelTvos360VideoPlayer].
  static Tvos360VideoPlayerPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [Tvos360VideoPlayerPlatform] when
  /// they register themselves.
  static set instance(Tvos360VideoPlayerPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }
}
