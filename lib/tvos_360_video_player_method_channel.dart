import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'tvos_360_video_player_platform_interface.dart';

/// An implementation of [Tvos360VideoPlayerPlatform] that uses method channels.
class MethodChannelTvos360VideoPlayer extends Tvos360VideoPlayerPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('tvos_360_video_player');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>('getPlatformVersion');
    return version;
  }
}
