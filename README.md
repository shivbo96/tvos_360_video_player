# tvos_360_video_player

A Flutter plugin for **360° / panoramic video playback** on **tvOS / Apple TV**.

Built with `SceneKit`, `AVFoundation`, and `SpriteKit` — renders equirectangular video mapped inside a 3D sphere, with full camera panning support via the Siri Remote D-pad.

**Owner:** [Shivam Mishra](https://github.com/shivbo96) — mishra.shivam1311@gmail.com

---

## Features

- Equirectangular 360° video rendered on a **3D SceneKit sphere** (300-segment, high resolution)
- Hardware video decoding via **AVFoundation** (`AVPlayer`)
- Video texture via **SpriteKit** (`SKVideoNode`)
- **Siri Remote D-pad** panning (native `UIPanGestureRecognizer`)
- Programmatic camera pan via Dart (`panCamera`)
- Playback controls: `loadUrl`, `play`, `pause`, `seekTo`
- Callbacks: `onReady`, `onPlaybackStateChanged`, `onPositionChanged`, `onError`
- 65° field of view, pitch clamped to ±90°

---

## Requirements

| Requirement | Version |
|---|---|
| Flutter | ≥ 3.3.0 |
| tvOS deployment target | 15.0+ |
| Xcode | 14+ |

---

## Usage

```dart
import 'package:tvos_360_video_player/tvos_360_video_player.dart';

Tvos360VideoPlayerView(
  onViewReady: (controller) async {
    await controller.loadUrl('https://example.com/360_video.mp4');
    await controller.play();
  },
)
```

### Controller API

```dart
// Load a 360° equirectangular video URL
await controller.loadUrl('https://…');

// Playback
await controller.play();
await controller.pause();
await controller.seekTo(Duration(seconds: 30));

// Programmatic camera pan (also handled automatically by Siri Remote)
// dx: horizontal delta in radians (positive = pan right)
// dy: vertical delta in radians (positive = tilt up)
await controller.panCamera(0.05, 0.0);

// State callbacks (ValueNotifier)
controller.isReadyNotifier.addListener(() { … });
controller.isPlayingNotifier.addListener(() { … });
controller.positionNotifier.addListener(() { … });   // int (seconds)
controller.durationNotifier.addListener(() { … });   // int (seconds)
controller.errorNotifier.addListener(() { … });      // String?
```

---

## How it works

```
AVPlayer (AVFoundation)
    │
    ▼
SKVideoNode (SpriteKit) ── mapped as texture ──▶ SCNSphere (SceneKit)
                                                       │
                                            Camera at sphere center
                                         (yaw/pitch via D-pad or Dart)
```

---

## Setup

### 1. Add to `pubspec.yaml`

```yaml
dependencies:
  tvos_360_video_player:
    path: ../plugins/tvos_360_video_player
```

### 2. Build

```bash
flutter run
```

---

## License

MIT License — Copyright © 2026 [Shivam Mishra](https://github.com/shivbo96)
