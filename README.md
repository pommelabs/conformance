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

Planned next: an Objective-C app with an asset catalog and launch storyboard,
then SwiftUI, Flutter and Expo apps.

## Layout

```
apps/<name>/
  <Name>.xcodeproj      the project, with a shared scheme
  <Name>/               sources
  app.json              scheme and what the built .ipa must contain
scripts/check-app.sh    archive, export and check one app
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
