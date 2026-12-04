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
| [hello-swift](apps/hello-swift) | hello-objc in Swift: `@main`, a struct, string interpolation. Exercises swiftc and the Swift overlays. |
| [hello-swiftui](apps/hello-swiftui) | Xcode 27.2's SwiftUI app template, unchanged in shape: a synchronized folder (objectVersion 77), `@main` App, `@State`, a button, `#Preview`, and generated asset symbols (`Image(.logo)`, `Color(.brand)`). Exercises cerise's SwiftUI SDK, banane's `#Preview` plugin and actool's Swift asset symbols. |
| [hello-deps](apps/hello-deps) | hello-swift with an Objective-C pod (CocoaPods, from a local podspec) and a Swift package (swift-collections' `DequeModule`). Exercises `pod install`, workspaces and package resolution. |
| [hello-rn](apps/hello-rn) | The React Native 0.88.1 template app on Swift Package Manager (no CocoaPods): npm, codegen and autolinking packages, the Hermes bundle phase and React Native's prebuilt React, ReactNativeDependencies and hermesvm frameworks. `node_modules` and `ios/build` aren't committed; `check-app.sh` recreates them. |
| [hello-rn-query](apps/hello-rn-query) | hello-rn plus networking: [TanStack Query](https://tanstack.com/query) fetches quotes from [dummyjson.com](https://dummyjson.com) (free, no key) with `fetch`, which goes through NSURLSession. The server waits 1.5 s while a timer counts, to show network I/O doesn't block the JavaScript thread. Needs network access at run time. |
| [hello-expo](apps/hello-expo) | A minimal Expo SDK 58 app with Expo Router: two screens in a native stack. `ios/` isn't committed; `check-app.sh` runs `npm ci`, `expo prebuild` and `pod install`. Exercises Expo's prebuild and autolinking, CocoaPods with React Native's and Expo's prebuilt xcframeworks, expo-modules-core's build phases (a nested `xcodebuild` of the ExpoModulesJSI Swift package), Expo's Swift macros, and react-native-screens, reanimated and gesture-handler. Off macOS, `check-app.sh` points `HERMES_CLI_PATH` at the host's hermesc and preloads `scripts/expo-scan-modules-off-macos.cjs`, so expo-modules-autolinking runs its @ExpoModule scan with expo-modules-macros' Linux or Windows scanner. |
| [hello-expo-list](apps/hello-expo-list) | A blank Expo SDK 58 app (no router) with a `FlatList` of 31 rows, each an image beside two lines of text. 30 rows cycle through six bundled PNGs, which Metro copies into the app's `assets/` folder and React Native's image loader decodes with UIImage; the first row loads a PNG from [dummyjson.com](https://dummyjson.com) through NSURLSession. Exercises React Native's `Image`, scrolling and row recycling on top of the hello-expo build path. The remote row needs network access at run time. |
| [hello-uniwind](apps/hello-uniwind) | hello-expo-list's build styled entirely with [Uniwind](https://uniwind.dev) 1.14 (Tailwind CSS 4 for React Native), across three tabbed pages: layout, spacing, typography, colours, borders, radii, shadows, opacity, transforms and linear gradients; light, dark and a custom `ocean` theme switched with `Uniwind.setTheme`, CSS variables, `ScopedTheme`, `ScopedVariables` and `light-dark()`; a custom breakpoint and platform, `active:`, `focus:`, `disabled:`, `data-[...]:` and `rtl:` variants; `@utility` with `hairlineWidth()`, `fontScale()` and `pixelRatio()`; `withUniwind` and `useResolveClassNames`. Uniwind's Metro plugin compiles `global.css` when the JS is bundled, so the native build is hello-expo-list's. |
| [hello-flutter](apps/hello-flutter) | Flutter 3.50.1's counter app template, with Flutter's Swift Package Manager integration off and no plugins. Exercises Flutter's `xcode_backend.sh` build phases (`flutter assemble`, gen_snapshot, `xcrun clang`, `plutil`, `rsync`), Base.lproj storyboards, the prebuilt Flutter.framework and its headers (UserNotifications, CoreMedia). `ios/Flutter/Generated.xcconfig` isn't committed; `check-app.sh` runs `flutter pub get` first. On Linux, release builds need banane's `scripts/flutter-gen-snapshot.sh`. |
| [hello-godot](apps/hello-godot) | A one-screen Godot 4.7.2 game (GDScript, Mobile renderer). `ios/` isn't committed: `check-app.sh` runs Godot's iOS export (`godot --headless --export-release iOS`), which writes an Xcode project with a Swift and C++ stub target, the game's `.pck`, and the engine as XCFrameworks of static libraries (libgodot, MoltenVK). Exercises XCFrameworks, a localized `InfoPlist.strings`, and a large static link against Metal, GameController, CoreHaptics, AVFAudio, OpenGLES, IOSurface and SwiftUI. Needs Godot and its iOS export template; set `GODOT` if the editor isn't `godot` on `PATH`. |
| [hello-godot-plugins](apps/hello-godot-plugins) | A Godot 4.6.1 game that uses Godot's official iOS plugins, [godot-ios-plugins](https://github.com/godotengine/godot-ios-plugins), unmodified (Game Center, in-app purchases, push notifications, iCloud key-value storage, the photo picker), plus Godot's built-in camera, haptics and speech. It pins 4.6.1, the newest Godot the plugins support. `native/build-plugins.sh` (run by `check-app.sh` as the app's `prebuild`) compiles the plugins from source against Godot's headers with `xcrun clang` and `xcodebuild -create-xcframework`; Godot's export links them into the Xcode project it writes in `xcode/`. Exercises GameKit, StoreKit, UserNotifications, Photos, `UIImagePickerController` and AVFoundation's capture devices, Metal, MetalFX and SwiftUI's scene phase from Godot 4.6's engine, system frameworks named by absolute path, and entitlements with `$(TeamIdentifierPrefix)`. Also needs SCons. |

Planned next: Flutter with plugins and Swift Package Manager.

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
                        `flutter pub get` first
  <Name>/app.json       Expo apps ("expo" in app.json): check-app.sh runs `npm ci`,
                        `expo prebuild --platform ios` and `pod install` first
  project.godot         Godot apps ("godot" in app.json): check-app.sh runs Godot's
                        iOS export, which writes ios/ (or the "godot_export"
                        path's directory), first
  "prebuild" in app.json
                        a script check-app.sh runs first, such as one that
                        compiles Godot plugins from source
scripts/check-app.sh    archive, export and check one app
scripts/expo-scan-modules-off-macos.cjs
                        lets Expo autolinking scan for modules off macOS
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

- Apps must be original work or permissively licensed, and build with stock
  Xcode.
- Never add Apple SDK files, or anything generated from them, to this repo.

## Reference outputs

`apps/<name>/reference/xcode-<version>/` and `corpus/` hold what Xcode
produces from our own inputs (compiled asset catalogs, storyboards, Info.plist
keys), made on a Mac for black-box comparison. They contain nothing from the
SDK or Xcode itself.
