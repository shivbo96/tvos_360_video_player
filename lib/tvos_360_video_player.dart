import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

class Tvos360VideoPlayerController {
  final MethodChannel _channel;
  
  // Listeners
  final ValueNotifier<bool> isPlayingNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<bool> isReadyNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<String?> errorNotifier = ValueNotifier<String?>(null);
  
  // Position Tracking
  final ValueNotifier<int> positionNotifier = ValueNotifier<int>(0);
  final ValueNotifier<int> durationNotifier = ValueNotifier<int>(0);

  Tvos360VideoPlayerController(int id)
      : _channel = MethodChannel('tvos_360_video_player_view_$id') {
    _channel.setMethodCallHandler(_handleMethodCall);
  }

  Future<void> _handleMethodCall(MethodCall call) async {
    switch (call.method) {
      case 'onReady':
        isReadyNotifier.value = true;
        break;
      case 'onError':
        errorNotifier.value = call.arguments['error']?.toString();
        break;
      case 'onPlaybackStateChanged':
        isPlayingNotifier.value = call.arguments['isPlaying'] as bool? ?? false;
        break;
      case 'onPositionChanged':
        final double pos = call.arguments['position'] as double? ?? 0.0;
        final double dur = call.arguments['duration'] as double? ?? 0.0;
        positionNotifier.value = pos.toInt();
        if (dur > 0 && durationNotifier.value != dur.toInt()) {
          durationNotifier.value = dur.toInt();
        }
        break;
    }
  }

  Future<void> loadUrl(String url) async {
    await _channel.invokeMethod('loadUrl', {'url': url});
  }

  Future<void> play() async {
    await _channel.invokeMethod('play');
  }

  Future<void> pause() async {
    await _channel.invokeMethod('pause');
  }

  Future<void> seekTo(Duration duration) async {
    await _channel.invokeMethod('seekTo', {'timeInSeconds': duration.inSeconds.toDouble()});
  }
  
  /// Explicitly pan the camera.
  /// Used if the native UIPanGestureRecognizer doesn't intercept Apple TV Remote focus.
  Future<void> panCamera(double dx, double dy) async {
    await _channel.invokeMethod('pan', {'dx': dx, 'dy': dy});
  }

  void dispose() {
    isPlayingNotifier.dispose();
    isReadyNotifier.dispose();
    errorNotifier.dispose();
    positionNotifier.dispose();
    durationNotifier.dispose();
  }
}

class Tvos360VideoPlayerView extends StatelessWidget {
  final Function(Tvos360VideoPlayerController) onViewReady;

  const Tvos360VideoPlayerView({
    super.key,
    required this.onViewReady,
  });

  @override
  Widget build(BuildContext context) {
    if (defaultTargetPlatform != TargetPlatform.iOS) {
      return Container(
        color: const Color(0xFF000000),
        child: const Center(
          child: Text(
            'tvOS/iOS 360 Video Player is not supported on this platform.',
            style: TextStyle(color: Color(0xFFFFFFFF)),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    // A RawKeyboardListener mapping can be wrapped around this UIkitView in the main app
    // to pass arrow key equivalents to the Tvos360VideoPlayerController.panCamera method if necessary!
    return SizedBox.expand(
      child: UiKitView(
        viewType: 'tvos_360_video_player_view',
        onPlatformViewCreated: (id) {
          onViewReady(Tvos360VideoPlayerController(id));
        },
        creationParamsCodec: const StandardMessageCodec(),
      ),
    );
  }
}
