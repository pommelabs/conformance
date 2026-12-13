# conformance

A pinned corpus of example iOS apps used to test Pomme Labs' toolchain:
banane (Xcode-compatible build tools) and cerise (the clean-room iOS SDK), and
later pomme (the simulator).

Each app is a normal Xcode project that also builds with Apple's Xcode on a
Mac. CI builds every app with pinned banane and cerise versions; anything that
fails becomes a fingerprinted gap (see banane's `docs/gaps.md`).

## Apps

| App | What it covers |
| --- | --- |
| [hello-objc](apps/hello-objc) | One-screen Objective-C UIKit app with a scene delegate. No storyboards, asset catalogs or Swift. |
| [hello-assets](apps/hello-assets) | hello-objc plus an asset catalog (app icon, named colour, 1x/2x/3x image) and a launch storyboard. Exercises `actool` and `ibtool`. |
| [hello-webkit](apps/hello-webkit) | hello-objc with a `WKWebView`: an inline HTML page whose script posts a message to the app (`WKScriptMessageHandler`), a navigation delegate, and `evaluateJavaScript:` reading the page's title back. No network. |
| [hello-maps](apps/hello-maps) | hello-objc with MapKit in a navigation controller: a map view showing the device's location, a segmented control for the standard, satellite and hybrid map types, Find (an `MKLocalSearch` that drops a pin, then `CLGeocoder` naming where the device is) and Route (`MKDirections`, drawn as an `MKPolyline` overlay with an `MKCircle` at the destination through `MKOverlayRenderer`s). Uses the network only when a button is tapped. |
| [hello-bench](apps/hello-bench) | A drawing-speed benchmark in Objective-C UIKit: a 200-row `UITableView` of rounded, shadowed cards with `CAGradientLayer` avatars and wrapping labels under a `UIBlurEffect` header whose progress bar a `CADisplayLink` moves every frame. From frame 60 to 300 the feed scrolls itself 6 pt a frame, so `pomme run --bench` measures scrolling without touch input. |
| [hello-opengl](apps/hello-opengl) | OpenGL ES in Objective-C, one screen of three panels that each draw a still frame: OpenGL ES 1.1 into a `CAEAGLLayer` (an OES framebuffer, a colour-array triangle, a blended texture-modulated fan and points), OpenGL ES 2.0 shaders (uniforms, a vertex buffer, a matrix and depth testing between crossing triangles) and GLKit (a `GLKViewController` with a depth-buffered `GLKView`, a `GLKBaseEffect` lighting a cube and a Core Graphics image loaded with `GLKTextureLoader`). |
| [hello-swift](apps/hello-swift) | hello-objc in Swift: `@main`, a struct, string interpolation. Exercises swiftc and the Swift overlays. |
| [hello-metal](apps/hello-metal) | hello-swift with Metal: a `.metal` file sharing a header with Swift (the bridging header), a render pipeline drawing a triangle into a `CAMetalLayer`, and a compute kernel adding into an atomic, checked from Swift. Exercises the Metal compiler and linker steps (`default.metallib`) and the Metal SDK. |
| [hello-swiftui](apps/hello-swiftui) | Xcode 27.2's SwiftUI app template, unchanged in shape: a synchronized folder (objectVersion 77), `@main` App, `@State`, a button, `#Preview`, and generated asset symbols (`Image(.logo)`, `Color(.brand)`). Exercises cerise's SwiftUI SDK, banane's `#Preview` plugin and actool's Swift asset symbols. |
| [hello-glass](apps/hello-glass) | iOS 26's Liquid Glass, over a busy backdrop so blur, refraction and tint show: SwiftUI's `glassEffect` (regular, clear, tinted, interactive; capsule, circle and rounded-rectangle shapes), `GlassEffectContainer` and the `.glass` and `.glassProminent` button styles; UIKit's `UIGlassEffect` and `UIGlassContainerEffect` in `UIVisualEffectView`s and the four glass `UIButton.Configuration`s (through `UIViewControllerRepresentable`); and the floating glass tab bar, glass navigation and bottom toolbars, and a sheet at a medium detent. Four Simulator screens. |
| [hello-deps](apps/hello-deps) | hello-swift with an Objective-C pod (CocoaPods, from a local podspec) and a Swift package (swift-collections' `DequeModule`). Exercises `pod install`, workspaces and package resolution. |
| [hello-rn](apps/hello-rn) | The React Native 0.88.1 template app on Swift Package Manager (no CocoaPods): npm, codegen and autolinking packages, the Hermes bundle phase and React Native's prebuilt React, ReactNativeDependencies and hermesvm frameworks. `node_modules` and `ios/build` aren't committed; `check-app.sh` recreates them. |
| [hello-rn-query](apps/hello-rn-query) | hello-rn plus networking: [TanStack Query](https://tanstack.com/query) fetches quotes from [dummyjson.com](https://dummyjson.com) (free, no key) with `fetch`, which goes through NSURLSession. The server waits 1.5 s while a timer counts, to show network I/O doesn't block the JavaScript thread. Needs network access at run time. |
| [hello-expo](apps/hello-expo) | A minimal Expo SDK 58 app with Expo Router: two screens in a native stack. `ios/` isn't committed; `check-app.sh` runs `npm ci`, `expo prebuild` and `pod install`. Exercises Expo's prebuild and autolinking, CocoaPods with React Native's and Expo's prebuilt xcframeworks, expo-modules-core's build phases (a nested `xcodebuild` of the ExpoModulesJSI Swift package), Expo's Swift macros, and react-native-screens, reanimated and gesture-handler. Off macOS, `check-app.sh` points `HERMES_CLI_PATH` at the host's hermesc and preloads `scripts/expo-scan-modules-off-macos.cjs`, so expo-modules-autolinking runs its @ExpoModule scan with expo-modules-macros' Linux or Windows scanner. |
| [hello-expo40](apps/hello-expo40) | Expo SDK 40's bare template (React Native 0.63), the last Expo SDK that supports iOS 10, built for iOS 10 with Node 14. The ios/ project is committed; `check-app.sh` runs `npm ci` and `pod install`. Exercises a CocoaPods build of React Native's and Expo's Objective-C and C++ from source (Folly, glog, Yoga, about 30 unimodules), glog's configure step (which links an armv7 test program, so it needs Apple's ld64) and JavaScriptCore instead of Hermes. Its `ios10-armv7` variant builds a universal armv7 and arm64 app. |
| [hello-expo-list](apps/hello-expo-list) | A blank Expo SDK 58 app (no router) with a `FlatList` of 31 rows, each an image beside two lines of text. 30 rows cycle through six bundled PNGs, which Metro copies into the app's `assets/` folder and React Native's image loader decodes with UIImage; the first row loads a PNG from [dummyjson.com](https://dummyjson.com) through NSURLSession. Exercises React Native's `Image`, scrolling and row recycling on top of the hello-expo build path. The remote row needs network access at run time. |
| [hello-uniwind](apps/hello-uniwind) | hello-expo-list's build styled entirely with [Uniwind](https://uniwind.dev) 1.14 (Tailwind CSS 4 for React Native), across three tabbed pages: layout, spacing, typography, colours, borders, radii, shadows, opacity, transforms and linear gradients; light, dark and a custom `ocean` theme switched with `Uniwind.setTheme`, CSS variables, `ScopedTheme`, `ScopedVariables` and `light-dark()`; a custom breakpoint and platform, `active:`, `focus:`, `disabled:`, `data-[...]:` and `rtl:` variants; `@utility` with `hairlineWidth()`, `fontScale()` and `pixelRatio()`; `withUniwind` and `useResolveClassNames`. Uniwind's Metro plugin compiles `global.css` when the JS is bundled, so the native build is hello-expo-list's. |
| [rn-primitives-nativewind](apps/rn-primitives-nativewind) | [rn-primitives](https://github.com/roninoss/rn-primitives)' `expo-nativewind` example app (MIT), as upstream apart from published npm versions in place of its monorepo's workspace packages and a move from its Expo SDK 55 to SDK 58 (React Native 0.88.1), which iOS 27's scene life cycle needs: Expo Router and a screen for each rn-primitives component (accordion, alert dialog, context and dropdown menus, menubar, popover, select, slider, switch, tabs, toggles, tooltip and more), styled with [NativeWind](https://www.nativewind.dev) 4 (Tailwind CSS 3) and CSS variables, with a light and dark theme kept in AsyncStorage. Exercises react-native-reanimated 4 with react-native-worklets, react-native-svg (lucide icons) and portals over the native stack. Built like hello-expo. |
| [hello-expo-ui](apps/hello-expo-ui) | A kitchen sink for [Expo UI](https://docs.expo.dev/versions/latest/sdk/ui/universal/)'s universal components (`@expo/ui` 58): an Expo Router list with a screen for each of `Host`, `Column`, `Row`, `Text`, `Button`, `ScrollView`, `Switch`, `Slider`, `Checkbox`, `BottomSheet`, `Collapsible`, `FieldGroup`, `Icon`, `List` and `ListItem`, `Picker`, `RNHostView`, `Spacer` and `TextInput` (a worklet `onChangeText` and `useNativeState`). On iOS they render through SwiftUI, so this builds @expo/ui's 160 Swift files against cerise's SwiftUI, Charts, CoreTransferable and Symbols. Built like hello-expo. |
| [hello-flutter](apps/hello-flutter) | Flutter 3.50.1's counter app template, with Flutter's Swift Package Manager integration off and no plugins. Exercises Flutter's `xcode_backend.sh` build phases (`flutter assemble`, gen_snapshot, `xcrun clang`, `plutil`, `rsync`), Base.lproj storyboards, the prebuilt Flutter.framework and its headers (UserNotifications, CoreMedia). `ios/Flutter/Generated.xcconfig` isn't committed; `check-app.sh` runs `flutter pub get` first. On Linux, release builds need banane's `scripts/flutter-gen-snapshot.sh`. |
| [tdesign-flutter](apps/tdesign-flutter) | [TDesign Flutter](https://github.com/Tencent/tdesign-flutter)'s example app (MIT) at its 1.1.1 release, the first Flutter app with plugins: a kitchen sink with a page for each TDesign component, themes and English and Chinese text. tdesign_flutter comes from pub.dev and the iOS runner is Flutter 3.50.1's (Swift, scene delegate, Swift Package Manager integration off). `check-app.sh` runs `flutter pub get`, then `pod install` in `ios/`. Exercises CocoaPods plugins built as frameworks (image_picker_ios in Objective-C, shared_preferences_foundation and url_launcher_ios in Swift), and Flutter's native-asset build hooks, which compile and link Dart's `objective_c` package with `xcrun --find clang`. Needs Swift Build. |
| [hello-godot](apps/hello-godot) | A one-screen Godot 4.7.2 game (GDScript, Mobile renderer). `ios/` isn't committed: `check-app.sh` runs Godot's iOS export (`godot --headless --export-release iOS`), which writes an Xcode project with a Swift and C++ stub target, the game's `.pck`, and the engine as XCFrameworks of static libraries (libgodot, MoltenVK). Exercises XCFrameworks, a localized `InfoPlist.strings`, and a large static link against Metal, GameController, CoreHaptics, AVFAudio, OpenGLES, IOSurface and SwiftUI. Needs Godot and its iOS export template; set `GODOT` if the editor isn't `godot` on `PATH`. |
| [firefox-ios](apps/firefox-ios) | Mozilla's [Firefox for iOS](https://github.com/mozilla-mobile/firefox-ios) (MPL 2.0) at its `firefox-v162.0` tag, unmodified. It isn't copied here: `check-app.sh` fetches the pinned commit into `upstream/` and runs the app's `prepare.sh` (the user-script webpack build and application-services' `nimbus-fml.sh`, as Firefox's `bootstrap.sh` does), then builds the Fennec scheme, Mozilla's developer build. A large Swift 6 app built around `WKWebView`: about 45 framework and app-extension targets, BrowserKit's local packages, remote Swift packages (Sentry, Glean, Kingfisher, swift-crypto, a Swift macro), application-services' Rust components as a binary XCFramework, and build phases that generate Swift with glean_parser and nimbus-fml. |
| [vlc-ios](apps/vlc-ios) | VideoLAN's [VLC for iOS](https://github.com/videolan/vlc-ios) (MPL 2.0 and GPLv2) at a pinned master commit, unmodified and fetched into `upstream/` like Firefox. `prepare.sh` runs `pod install`; it builds the VLC-iOS-no-watch scheme of `VLC.xcworkspace`. A mixed Objective-C and Swift UIKit media player: VLCKit and VLCMediaLibraryKit as remote Swift packages with binary XCFrameworks, CocoaPods for cloud services (some from git), storyboards, xibs, asset catalogs, a WidgetKit extension and about 40 localizations. `make-media.sh` generates the test media (two test-pattern videos, four tagged sine-tone songs) with ffmpeg, so its 22 Simulator screens show a library. |
| [utm-se](apps/utm-se) | [UTM](https://github.com/utmapp/UTM) SE (Apache 2.0; QEMU is GPL) at its `v5.0.9-2` tag, unmodified and fetched into `upstream/` like Firefox. `prepare.sh` downloads UTM's prebuilt `Sysroot-ios-tci-arm64` (QEMU with its TCI interpreter, so no JIT, plus glib, SPICE and gstreamer as about 60 frameworks, 3.1 GB) from UTM's own CI run, which needs `gh` signed in. Builds the iOS-SE scheme: SwiftUI and UIKit with Objective-C services, local and remote Swift packages (QEMUKit, CocoaSpice, SwiftTerm, SwiftConnect over Network.framework), Metal shaders, `NSXPCConnection` and an ExtensionKit helper extension. `make-freedos-vm.sh` writes a FreeDOS 1.4 LiveCD VM for the app's Documents. It builds with banane, and in pomme it boots the FreeDOS LiveCD to its welcome screen; [its README](apps/utm-se/README.md) lists what's still open. |
| [cookbook-*](scripts/cookbook/recipes.txt) | 223 recipes from Erica Sadun's [iPhone 3.0 Developer's Cookbook](https://github.com/erica/iphone-3.0-cookbook-) (BSD licence), one app each: small Objective-C apps for iPhone OS 3 with manual retain and release, from chapters 2 (Xcode: leak, cache and zombie demos), 3 (Objective-C and Foundation), 4 (building interfaces in code and Interface Builder), 5 (view controllers, navigation and tab bars), 6 (views, transforms, UIView and Core Animation transitions), 7 (images and bitmaps with Core Graphics), 8 (touches, archiving and undo), 9 (buttons, switches, sliders, toolbars, page controls, text fields and text views), 10 (alerts, action sheets, progress and activity indicators, badges, system sounds and the volume alert), 11 (tables, custom cells from Interface Builder, sections, index, editing, search display controllers, pickers), 12 (GameKit peer-to-peer sessions, the peer picker and voice chat, Bonjour services and TCP connections, sharing through the pasteboard), 13 (reachability, downloads, authentication, XML and web browsing, FTP with CFNetwork streams), 14 (device information, sysctl, battery, proximity, orientation, the accelerometer, shake detection, disk space), 15 (audio playback and recording with AVAudioPlayer, AVAudioRecorder and Audio Queues, the audio session, movie playback, video editing, the media picker and media queries), 16 (registering for push notifications), 17 (Core Location and MapKit: positions, headings, reverse geocoding, map views, the user's location and annotations), 18 (the Address Book: contacts, images, the people picker and the person, new-person and unknown-person view controllers), 19 (Core Data: models from Xcode 3's model editor, fetched results controllers, editing and undo), 20 (StoreKit products, purchases and receipts) and 21 (accessibility, settings). Each builds for arm64 and, as its `ios3-armv6-armv7` variant, for the first iPhones (armv6 and armv7, iPhone OS 3.1). Recipes that use private API are left out; ones that use the network, the camera or the iPod library are in, since building them needs none of those. `scripts/import-cookbook.py` copies them as they are, Xcode 3 (archive format) xibs included, which today's Xcode no longer opens but banane compiles; it only adds a scene delegate that moves the app delegate's window into its scene (iOS 27 requires scenes), the current SDK, a shared scheme and a bundle identifier, and swaps Play Audio's (15-01) music, recordings not all in the public domain, for a second of silence. |

Planned next: Flutter's Swift Package Manager integration.

## Layout

```
apps/<name>/
  <Name>.xcodeproj      the project, with a shared scheme
  <Name>/               sources
  app.json              scheme and what the built .ipa must contain
  Podfile, Podfile.lock CocoaPods apps: check-app.sh runs `pod install` first
  <Name>/package.json   React Native apps ("react_native" in app.json): check-app.sh
                        runs `npm ci` and `react-native spm update` first
  pubspec.yaml          Flutter apps ("flutter" in app.json): check-app.sh runs
                        `flutter pub get` first, then `pod install` if ios/
                        has a Podfile
  <Name>/app.json       Expo apps ("expo" in app.json): check-app.sh runs `npm ci`,
                        `expo prebuild --platform ios` and `pod install` first
  project.godot         Godot apps ("godot" in app.json): check-app.sh runs Godot's
                        iOS export, which writes ios/, first
  "npm" in app.json     apps with a package.json and no React Native or Expo step
                        of their own (React Native 0.63, Expo SDK 40 bare apps):
                        check-app.sh runs `npm ci` there first; "pods" may name
                        the folder holding the Podfile
  "node_version" in app.json
                        the Node major version an app's own tools need, when
                        today's Node breaks them (Expo SDK 40's Metro needs
                        Node 16 or earlier): check-app.sh fetches npm's `node`
                        package of that version and puts it first on PATH after
                        `npm ci`. Pin an app's tools rather than patch the app
                        around a newer one
  "variants" in app.json
                        other ways to build the app: a name, an iOS deployment
                        target and architectures (see below)
  "simulator": false in app.json
                        the app doesn't build for the Simulator (five cookbook
                        recipes use Apple's KeychainItemWrapper, which stops a
                        Simulator build with #error), so banane's CI doesn't
                        build it for the Simulator and it has no screens.json
  screens.json          screens to compare with the iOS Simulator (see below)
  reference/simulator/  the Simulator's screenshot of each screen
  prepare.sh            Apps built from another repository ("upstream" in app.json:
                        its git URL and a pinned commit): check-app.sh fetches the
                        commit into upstream/ and runs prepare.sh there first
scripts/check-app.sh    archive, export and check one app
scripts/capture-simulator.sh
                        take an app's Simulator reference screenshots (Mac only)
scripts/expo-scan-modules-off-macos.cjs
                        lets Expo autolinking scan for modules off macOS
scripts/import-cookbook.py
                        imports iPhone 3.0 Cookbook recipes as cookbook-* apps
                        (scripts/cookbook/recipes.txt lists them)
```

## Running

With banane's tools on `PATH` and a cerise SDK registered
(`banane sdk add <path>/iPhoneOS.sdk`):

```sh
scripts/check-app.sh apps/hello-objc
```

The same script runs against Apple's `xcodebuild` on a Mac, which is how the
expectations are checked against the real thing.

## Rules for apps

- Apps must be original work or permissively licensed. They are real
  projects that banane must build as they are, whichever Xcode made them.
  An app made with an older Xcode than today's says which in `app.json`
  (`"xcode": "3.1"`); see [Xcode versions](#xcode-versions) for what a Mac
  can still check. Apps under a copyleft licence, such as Firefox's MPL, are fetched
  from upstream at a pinned commit instead of copied in.
- Never add Apple SDK files, or anything generated from them, to this repo.

## Xcode versions

Most apps are made with today's Xcode, and a Mac with it checks them: Apple's
`xcodebuild` builds them with `check-app.sh` (the expectations come from
that), and `capture-simulator.sh` takes their Simulator screenshots. An app
made with an older Xcode records it as `"xcode"` in `app.json`; banane must
build it as it is, but today's Xcode can't always open it. The Simulator
still runs what banane builds, so such an app's screenshots are taken from
banane's Simulator build (banane's CI uploads one per app): pass it to
`capture-simulator.sh` as `APP`.

| Made with | Today's Xcode builds it | Simulator screenshots | Apps |
| --- | --- | --- | --- |
| Xcode 4 and later (the default) | yes | yes | all but the cookbook |
| Xcode 3 (`"xcode": "3.1"`) | no: Xcode 3's archive-format xibs no longer open | yes, from banane's build (`APP=`) | `cookbook-*` |

`scripts/xcode-supports.sh` encodes the build column: `check-app.sh` skips an
app Apple's Xcode can't build, and `capture-simulator.sh` asks for `APP`.

## Variants

By default an app is built with its project's own settings and must come out
as a single arm64 executable. An app that should also build for older iPhones
lists variants in `app.json`:

```json
"variants": [
  {"name": "ios10-armv7", "archs": ["armv7", "arm64"], "deployment_target": "10.0"}
]
```

`CHECK_APP_VARIANT=ios10-armv7 scripts/check-app.sh apps/hello-expo40` builds
with `ARCHS`, `ONLY_ACTIVE_ARCH=NO` and `IPHONEOS_DEPLOYMENT_TARGET` set from
the variant, then checks the executable has exactly those slices, each with
that minimum iOS. `expect.deployment_target` checks the default build's
minimum iOS the same way. armv6 and armv7 need Apple's ld64 (banane's
`scripts/build-ld64.sh`).

## Signing

`signing/fastlane/Fastfile` has one lane, `sign`, that signs an app the way a
fastlane user would: it creates a keychain, imports the certificates and
profiles (`import_certificate`, `install_provisioning_profile`), archives and
exports with `gym`, then checks the IPA with `verify_build`. It runs the same
on a Mac with Xcode and on Linux with banane, so the two outputs can be
compared:

```sh
scripts/check-signing-fastlane.sh apps/hello-objc out/ \
  method:app-store team:TEAMID bundle_id:com.example.hello \
  certificates:dist.p12 profiles:appstore.mobileprovision \
  export_profile:"My App Store Profile"
scripts/compare-signing.py xcode/signing.json out/signing.json
```

`check-signing-fastlane.sh` writes `signing.json`, a summary of each signed
bundle in the IPA (identifier, signing authority, team, entitlements and
embedded profile), made by `scripts/signing-summary.py`. `compare-signing.py`
prints any difference and exits 1. The p12 password comes from
`SIGNING_P12_PASSWORD`. Off macOS, the Fastfile loads
`scripts/fastlane-off-macos.rb`, which tells fastlane where Xcode is from
`xcode-select -p` and `xcodebuild -version`, since fastlane only looks for it
on macOS.

## Reference outputs

`apps/<name>/reference/xcode-<version>/` and `corpus/` hold what Xcode
produces from our own inputs (compiled asset catalogs, storyboards, Info.plist
keys), made on a Mac for black-box comparison. They contain nothing from the
SDK or Xcode itself.

## Simulator screenshots

An app with a `screens.json` lists screens to compare, pixel for pixel, with
the real iOS Simulator:

```json
{
  "screens": [
    {"name": "launch", "seconds": 2},
    {"name": "tapped", "seconds": 3, "taps": [{"x": 201, "y": 571, "at": 1.5}],
     "mask": [[16, 120, 370, 40]], "tolerance": 0.01}
  ]
}
```

Each screen launches the app, taps at `taps` (points, `at` seconds after
launch) and takes a screenshot after `seconds`. `swipes`
(`{"x": 200, "y": 700, "to": [200, 200], "at": 3}`) drag between two
points, and `type` (`{"text": "Co", "at": 4}`) types into the focused
field. `mask` leaves out extra X,Y,W,H rectangles in points, such as a
clock or a remote image; the status bar and home indicator always are.

Two keys at the top of `screens.json` set up the app's data: `"fresh": true`
starts each screen from a new install (pomme: a new, empty data container),
and `"documents": "make-media.sh"` runs that script, from the app's folder,
with the app's `Documents` folder before each launch (a screen with
`"documents": false` skips it).

On a Mac with Xcode, `scripts/capture-simulator.sh apps/<name>` takes the
references on a fresh iPhone 17 Pro in light mode, with the status bar fixed
at 9:41, into `apps/<name>/reference/simulator/<screen>.png`, and records the
Xcode and runtime versions in `simulator.json`. Screens with taps need
[AXe](https://github.com/cameroncooke/AXe) (`brew install cameroncooke/axe/axe`).
Retake them when Xcode or the app changes.

pomme's CI runs each screen in pomme and scores the share of the screen that
differs from the reference (pomme's `scripts/visual-check.py`). pomme doesn't
match the Simulator exactly yet, so each score is held to the one recorded in
pomme's `visual-scores.json`: a screen that drifts further from the
Simulator, like a card that stops drawing, fails CI.
