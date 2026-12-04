# hello-godot-plugins

A Godot 4.6.1 game that uses Godot's official iOS plugins, the way real
Godot games reach Apple's services: a grid of buttons, each calling one plugin from GDScript
(`main.gd`), and a log of what comes back.

| Button | Plugin | iOS framework |
| --- | --- | --- |
| Game Center: sign in, post score, dashboard | `GameCenter` (official) | GameKit |
| Buy 100 coins, Restore purchases | `InAppStore` (official) | StoreKit |
| Push notifications | `APN` (official) | UserNotifications |
| iCloud: save taps | `ICloud` (official) | Foundation (`NSUbiquitousKeyValueStore`) |
| Pick a photo | `PhotoPicker` (official) | UIKit (`UIImagePickerController`), Photos, AVFoundation |
| Cameras | Godot's `CameraServer` | AVFoundation |
| Haptics | Godot's `Input.vibrate_handheld` | Core Haptics |
| Speak | Godot's `DisplayServer.tts_speak` | AVFAudio (speech synthesis) |

The official plugins come from
[godot-ios-plugins](https://github.com/godotengine/godot-ios-plugins) (MIT),
pinned in `native/build-plugins.sh` and used unmodified. They support Godot
up to 4.6 (newer engines moved headers they include), so the game pins Godot
4.6.1. Their camera plugin isn't used: Godot 4 has camera support built in.

## Building

Godot iOS plugins are static libraries compiled against the engine's
headers, and Godot's export links the ones in `ios/plugins/` into the Xcode
project it writes. Neither is committed. `scripts/check-app.sh` runs, in
this app's directory:

```sh
native/build-plugins.sh     # ios/plugins/*.xcframework and *.gdip
godot --headless --path . --import
godot --headless --path . --export-release iOS xcode/HelloGodotPlugins.ipa
```

then builds `xcode/HelloGodotPlugins.xcodeproj`. `build-plugins.sh` fetches
Godot's source at the version `app.json` pins, generates the few headers
Godot's build writes (with SCons: `pip install scons`), and compiles each
plugin with `xcrun clang` (with the flags of the plugins' SConstruct, whose
own scripts need Xcode's compiler driver), `xcrun libtool` and `xcodebuild
-create-xcframework`, Xcode's or banane's. It builds for devices only.

The export needs Godot 4.6.1 and its iOS export template. The
export preset turns the plugins on and sets the Game Center, push
notification and iCloud key-value entitlements, and the
photo library and camera usage descriptions. `application/app_store_team_id`
is a placeholder; the build is signed ad hoc, so the services themselves
need a real team and provisioning profile to work on a device.
