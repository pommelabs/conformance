# tdesign-flutter

[TDesign Flutter](https://github.com/Tencent/tdesign-flutter)'s example app
(`tdesign-component/example`, MIT, see [LICENSE](LICENSE)) at commit
`72d13d51` ("release 1.1.1"), for banane's and pomme's conformance tests.

Changes from upstream:

- `tdesign_flutter: 1.1.1` from pub.dev instead of `path: ../`, and the
  repository's `packages/css2token` copied into `packages/`.
- The tests, the `integration_test` dev dependency and the non-iOS platform
  folders are left out.
- `ios/` is Flutter 3.50.1's runner (`flutter create --platforms ios`: a
  Swift app and scene delegate, which iOS 27 requires) in place of upstream's
  Objective-C one, with upstream's camera, microphone and photo library usage
  strings. Swift Package Manager integration is off, so the plugins
  (image_picker, shared_preferences, url_launcher) come from CocoaPods.
- `debugShowCheckedModeBanner: false` on the `MaterialApp` in `lib/main.dart`,
  so the debug build the Simulator references are taken from shows no DEBUG
  banner.

`ios/Pods` and `ios/Flutter/Generated.xcconfig` aren't committed:
`scripts/check-app.sh` runs `flutter pub get` and `pod install` first.
