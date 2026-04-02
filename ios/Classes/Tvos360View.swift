import Flutter
import UIKit
import SceneKit
import SpriteKit
import AVFoundation

class Tvos360View: NSObject, FlutterPlatformView {
    private let _view: SCNView
    private let methodChannel: FlutterMethodChannel
    private var player: AVPlayer?
    private var timeObserverToken: Any?
    
    // SceneKit variables
    private var cameraNode: SCNNode!
    private var cameraCurrentPosition = CGPoint(x: .pi, y: 0.0) // Start looking forward
    
    init(frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?, binaryMessenger messenger: FlutterBinaryMessenger) {
        _view = SCNView(frame: frame)
        _view.backgroundColor = .black
        _view.isOpaque = true
        _view.isPlaying = true
        
        methodChannel = FlutterMethodChannel(name: "tvos_360_video_player_view_\(viewId)", binaryMessenger: messenger)
        super.init()
        
        methodChannel.setMethodCallHandler { [weak self] (call, result) in
            self?.handle(call, result: result)
        }
    }
    
    func view() -> UIView {
        return _view
    }
    
    private func setupScene(with player: AVPlayer) {
        let scene = SCNScene()
        _view.scene = scene
        
        // Setup Camera
        let camera = SCNCamera()
        camera.fieldOfView = 65.0 
        cameraNode = SCNNode()
        cameraNode.camera = camera
        cameraNode.position = SCNVector3(x: 0, y: 0, z: 0)
        cameraNode.eulerAngles = SCNVector3(x: 0, y: Float(cameraCurrentPosition.x), z: 0)
        scene.rootNode.addChildNode(cameraNode)
        
        // Setup Sphere
        let sphere = SCNSphere(radius: 100.0)
        sphere.segmentCount = 300 // High res sphere for smooth rendering
        
        // Setup Video Texture
        let videoNode = SKVideoNode(avPlayer: player)
        let size = CGSize(width: 2048, height: 1024)
        videoNode.size = size
        videoNode.position = CGPoint(x: size.width/2, y: size.height/2)
        // SKVideoNode must be played to render textures
        videoNode.play()
        
        let skScene = SKScene(size: size)
        skScene.addChild(videoNode)
        
        let material = SCNMaterial()
        material.diffuse.contents = skScene
        material.isDoubleSided = true
        sphere.firstMaterial = material
        
        let sphereNode = SCNNode(geometry: sphere)
        sphereNode.position = SCNVector3(x: 0, y: 0, z: 0)
        // Flip the sphere inside out (x: -1) and fix upside-down texture mapping (y: -1)
        sphereNode.scale = SCNVector3(x: -1, y: -1, z: 1) 
        scene.rootNode.addChildNode(sphereNode)
        
        // Add native D-pad gesture for Siri Remote PANNING!
        let panGesture = UIPanGestureRecognizer(target: self, action: #selector(handlePanGesture(_:)))
        _view.addGestureRecognizer(panGesture)
    }
    
    @objc func handlePanGesture(_ gesture: UIPanGestureRecognizer) {
        let translation = gesture.translation(in: _view)
        // Sensitivity multipliers
        let dx = translation.x * 0.003
        let dy = translation.y * 0.003
        
        applyCameraRotation(dx: dx, dy: dy)
        gesture.setTranslation(.zero, in: _view) // Reset translation
    }
    
    private func applyCameraRotation(dx: CGFloat, dy: CGFloat) {
        var position = cameraCurrentPosition
        position.x -= dx
        position.y -= dy
        
        // Clamp Y angle so we don't flip upside down
        let halfPi = CGFloat.pi / 2
        position.y = max(-halfPi, min(halfPi, position.y))
        
        cameraCurrentPosition = position
        
        // Apply to Camera's Euler Angles (pitch=x, yaw=y, roll=z in SceneKit)
        cameraNode.eulerAngles = SCNVector3(x: Float(position.y), y: Float(position.x), z: 0)
    }

    private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "loadUrl":
            do {
                try AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback)
                try AVAudioSession.sharedInstance().setActive(true)
            } catch {
                print("Failed to set AVAudioSession category: \(error)")
            }
            if let args = call.arguments as? [String: Any], let urlString = args["url"] as? String, let url = URL(string: urlString) {
                let playerItem = AVPlayerItem(url: url)
                let newPlayer = AVPlayer(playerItem: playerItem)
                
                setupScene(with: newPlayer)
                
                if self.player != nil {
                   self.player?.currentItem?.removeObserver(self, forKeyPath: "status")
                   if let token = timeObserverToken {
                      self.player?.removeTimeObserver(token)
                   }
                }
                self.player = newPlayer
                
                // Add Status Observer
                newPlayer.currentItem?.addObserver(self, forKeyPath: "status", options: [.new, .initial], context: nil)
                
                // Add Time Observer
                let interval = CMTime(seconds: 0.5, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
                timeObserverToken = newPlayer.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
                    guard let self = self else { return }
                    let duration = newPlayer.currentItem?.duration.seconds ?? 0
                    self.methodChannel.invokeMethod("onPositionChanged", arguments: ["position": time.seconds, "duration": duration.isNaN ? 0 : duration])
                }
                
                result(nil)
            } else {
                result(FlutterError(code: "INVALID_URL", message: "Missing or invalid URL", details: nil))
            }
        case "play":
            player?.play()
            methodChannel.invokeMethod("onPlaybackStateChanged", arguments: ["isPlaying": true])
            result(nil)
        case "pause":
            player?.pause()
            methodChannel.invokeMethod("onPlaybackStateChanged", arguments: ["isPlaying": false])
            result(nil)
        case "seekTo":
            if let args = call.arguments as? [String: Any], let timeInSeconds = args["timeInSeconds"] as? Double {
                let time = CMTime(seconds: timeInSeconds, preferredTimescale: 1000)
                player?.seek(to: time, completionHandler: { success in
                    result(success)
                })
            } else {
                result(FlutterError(code: "INVALID_ARGS", message: "Missing timeInSeconds", details: nil))
            }
        case "getPosition":
            let position = player?.currentTime().seconds ?? 0
            result(position)
        case "getDuration":
            let duration = player?.currentItem?.duration.seconds ?? 0
            result(duration.isNaN ? 0 : duration)
        case "pan":
            // Optional programmatic panning via Dart
            if let args = call.arguments as? [String: Any], let dx = args["dx"] as? Double, let dy = args["dy"] as? Double {
                applyCameraRotation(dx: CGFloat(dx), dy: CGFloat(dy))
                result(nil)
            }
        default:
            result(FlutterMethodNotImplemented)
        }
    }
    
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
        if keyPath == "status", let item = object as? AVPlayerItem {
            if item.status == .readyToPlay {
                methodChannel.invokeMethod("onReady", arguments: nil)
            } else if item.status == .failed {
                let errorMsg = item.error?.localizedDescription ?? "Unknown AVPlayerItem error"
                print("AVPlayerItem failed: \(errorMsg)")
                methodChannel.invokeMethod("onError", arguments: ["error": errorMsg])
            }
        }
    }
    
    deinit {
        player?.currentItem?.removeObserver(self, forKeyPath: "status")
        if let token = timeObserverToken {
           player?.removeTimeObserver(token)
        }
    }
}
