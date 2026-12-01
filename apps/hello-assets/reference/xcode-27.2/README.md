# hello-assets: Xcode 27.2 (27B52) reference outputs

Outputs that Xcode produced from this app's own inputs. They show what correct
looks like for banane's asset catalog and storyboard compilation. Nothing here
comes from the SDK or Xcode.app, and the executable is left out.

How they were made:

- Device build: `xcodebuild ... -configuration Release -sdk iphoneos
  -destination generic/platform=iOS CODE_SIGNING_ALLOWED=NO archive`.
  `scripts/check-app.sh` can't run as is against Xcode on a Mac without a
  signing team: Xcode refuses an ad-hoc archive ("has entitlements that
  require signing with a development certificate"), and `-exportArchive`
  fails with "No Team Found in Archive". So the .app was taken from the
  archive and ad-hoc signed with `codesign -s - --force --timestamp=none`.
  This affects only `_CodeSignature` and the executable's size in files.txt.
- Simulator build: `-sdk iphonesimulator`, Release, `CODE_SIGNING_ALLOWED=NO`.
  It was installed and launched on an iPhone 17 simulator running iOS 27.2,
  and the screenshot was taken after 5 seconds, while the app was still
  running.

Files:

- `files.txt`: each file in the device .app, with its size in bytes.
- `Info.plist`: the device .app's Info.plist, converted to XML.
- `Assets.car` and `assetutil-info.json`: the compiled catalog, and the output
  of `xcrun assetutil --info`.
- `AppIcon60x60@2x.png` and `AppIcon76x76@2x~ipad.png`: the loose icons that
  actool placed in the .app.
- `LaunchScreen.storyboardc/`: the compiled launch storyboard.
- `assetcatalog_generated_info.plist` and `..._thinned`: actool's partial
  Info.plist, taken from the intermediates.
- `build-commands.txt`: the CompileStoryboard, GenerateAssetSymbols,
  CompileAssetCatalogVariant, LinkStoryboards and LinkAssetCatalog steps from
  the build log. Local paths are replaced with `$SRCROOT` and
  `$DERIVED_DATA`.
- `simulator-screenshot.png`: the app running in the simulator.
