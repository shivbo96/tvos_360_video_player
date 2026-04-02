#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint tvos_360_video_player.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'tvos_360_video_player'
  s.version          = '0.0.1'
  s.summary          = '360° / panoramic video player for tvOS / Apple TV — Flutter plugin.'
  s.description      = <<-DESC
A Flutter plugin for 360° / panoramic video playback on tvOS and Apple TV.
Built with SceneKit, AVFoundation, and SpriteKit.
Owner: Shivam Mishra <mishra.shivam1311@gmail.com>
                       DESC
  s.homepage         = 'https://github.com/shivbo96/tvos_360_video_player'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Shivam Mishra' => 'mishra.shivam1311@gmail.com' }
  s.source           = { :git => 'https://github.com/shivbo96/tvos_360_video_player.git', :tag => s.version.to_s }
  s.source_files = 'Classes/**/*'
  s.dependency 'Flutter'
  s.platform = :ios, '13.0'
  s.tvos.deployment_target = '15.0'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 
    'DEFINES_MODULE' => 'YES', 
    'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386',
    'FRAMEWORK_SEARCH_PATHS' => '$(inherited) "${BUILT_PRODUCTS_DIR}" "${PODS_ROOT}/../Flutter"'
  }
  s.swift_version = '5.0'

  # If your plugin requires a privacy manifest, for example if it uses any
  # required reason APIs, update the PrivacyInfo.xcprivacy file to describe your
  # plugin's privacy impact, and then uncomment this line. For more information,
  # see https://developer.apple.com/documentation/bundleresources/privacy_manifest_files
  # s.resource_bundles = {'tvos_360_video_player_privacy' => ['Resources/PrivacyInfo.xcprivacy']}
end
