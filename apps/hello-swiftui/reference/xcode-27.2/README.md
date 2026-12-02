# hello-swiftui: Xcode 27.2 (27B52) reference

Black-box outputs from building this app with Xcode 27.2, build 27B52, on a
Mac. Nothing here was copied from the SDK or Xcode.app. In these files,
`$ARCHIVE`, `$DERIVED_DATA`, `$ARCHIVE_DERIVED_DATA` and `$SRCROOT` stand for
local paths, and `~` for the home directory.

Commands, run in `apps/hello-swiftui` (the project has no shared scheme, so
Xcode made one):

    xcodebuild -project HelloSwiftUI.xcodeproj -scheme HelloSwiftUI -configuration Release \
      -sdk iphoneos -archivePath $HS/HelloSwiftUI.xcarchive CODE_SIGNING_ALLOWED=NO \
      OTHER_SWIFT_FLAGS='$(inherited) -Xfrontend -dump-macro-expansions' archive

    xcodebuild -project HelloSwiftUI.xcodeproj -scheme HelloSwiftUI -configuration Debug \
      -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' \
      -derivedDataPath $HS/dd CODE_SIGNING_ALLOWED=NO build

    otool -L / otool -l / xcrun dyld_info -imports   (on the built binaries)
    xcrun swift-demangle < device-imports.txt > device-imports-demangled.txt
    plutil -convert xml1 -o Info.plist HelloSwiftUI.app/Info.plist

    xcrun simctl install <iPhone 17, iOS 27.2 UDID> HelloSwiftUI.app   (simulator Debug build)
    xcrun simctl launch  <UDID> dev.pommelabs.conformance.HelloSwiftUI
    xcrun simctl io <UDID> screenshot sim-screenshot.png                (5 s after launch)

`$HS` was a scratch folder on the Mac.

Files:

- `device-swiftc-commands.txt`, `sim-swiftc-commands.txt`: the SwiftDriver,
  SwiftCompile, SwiftEmitModule, GenerateAssetSymbols and
  CompileAssetCatalogVariant (both `actool`), LinkAssetCatalog, Ld,
  CreateUniversalBinary, ProcessInfoPlistFile and CopySwiftLibs steps from
  the build logs, with full command lines. The device commands carry the
  extra `-Xfrontend -dump-macro-expansions`; Xcode adds nothing else for
  macros (no `-load-plugin*` or `-plugin-path` flags appear on the command
  line).
- `macro-expansions.txt`: what `-dump-macro-expansions` printed while
  compiling the device build (Release, WMO). Six expansions, all from
  ContentView.swift: `@State` is a macro in this SDK (peer, accessor and
  nested `_StatePropertyWrapperStorage` / `_StateProjectedValue` /
  `_StateInitialStoredValue` accessor expansions for `taps`), and `#Preview`
  expands to a `DeveloperToolsSupport.PreviewRegistry` struct.
- `GeneratedAssetSymbols.swift`: written by the GenerateAssetSymbols step to
  `DerivedSources/`. Identical in the device and simulator builds. It defines
  `ColorResource.brand` and `ImageResource.logo` plus the UIKit / AppKit /
  SwiftUI convenience extensions; AccentColor and AppIcon get no symbols.
- `device-imports.txt` (169 imports: 88 SwiftUI, 42 libswiftCore,
  16 libSystem, 13 libswift_Concurrency, 5 libobjc, 4 DeveloperToolsSupport,
  1 Foundation) and `device-imports-demangled.txt` (the same, through plain
  `swift-demangle`).
- `sim-imports.txt`, `sim-otool-L.txt`: the stub `HelloSwiftUI` and
  `HelloSwiftUI.debug.dylib`, both architectures.
- `device-otool-L.txt`, `device-load-commands.txt`, `Info.plist`,
  `device-app-files.txt`, `sim-screenshot.png`.

Both builds succeeded. The only warnings were xcodebuild's "Using the first
of multiple matching destinations" on the archive and, from
appintentsmetadataprocessor, "Metadata extraction skipped, no
AppIntents.framework dependency found" on both builds.

Notes:

- Deployment target is iOS 17.0. Device binary: arm64 only, minos 17.0,
  sdk 27.2, LC_RPATHs `/usr/lib/swift` and `@executable_path/Frameworks`.
- The device app is `HelloSwiftUI`, `Info.plist`, `PkgInfo`, `Assets.car`,
  `AppIcon60x60@2x.png` and `AppIcon76x76@2x~ipad.png`. No `Frameworks/`,
  no embedded `libswift*.dylib`.
- Device links Foundation, libobjc, libSystem, DeveloperToolsSupport and
  SwiftUI strongly and UIKit weakly; libswiftCore and libswift_Concurrency
  are strong, the other `/usr/lib/swift` libraries weak (autolinking). In
  the simulator debug dylib UIKit, libswiftCoreFoundation and
  libswiftObjectiveC are strong instead.
- The Debug simulator build uses the debug-dylib layout: a small universal
  (x86_64, arm64) `HelloSwiftUI` stub linking `@rpath/HelloSwiftUI.debug.dylib`
  and libSystem, plus `HelloSwiftUI.debug.dylib` and `__preview.dylib`.
- The simulator build launched on an iPhone 17 (iOS 27.2) and showed the
  Logo image (brown circle), a blue globe, "Hello from SwiftUI",
  "Tapped 0 times" and a blue "Tap me" button on a light Brand-tinted
  background (sim-screenshot.png). I did not take a tapped screenshot:
  simctl has no tap command and I had no other input tool set up.
