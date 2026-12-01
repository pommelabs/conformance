# hello-swift: Xcode 27.2 (27B52) reference

Black-box outputs from building this app with Xcode 27.2, build 27B52, on a
Mac. Nothing here was copied from the SDK or Xcode.app. In these files,
`$ARCHIVE`, `$DERIVED_DATA`, `$ARCHIVE_DERIVED_DATA` and `$SRCROOT` stand for
local paths, and `~` for the home directory.

Commands, run in `apps/hello-swift`:

    xcodebuild -project HelloSwift.xcodeproj -scheme HelloSwift -configuration Release \
      -sdk iphoneos -archivePath $HS/HelloSwift.xcarchive CODE_SIGNING_ALLOWED=NO archive

    xcodebuild -project HelloSwift.xcodeproj -scheme HelloSwift -configuration Debug \
      -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' \
      -derivedDataPath $HS/dd CODE_SIGNING_ALLOWED=NO build

    otool -L / otool -l / xcrun dyld_info -imports   (on the built binaries)
    plutil -convert xml1 -o Info.plist HelloSwift.app/Info.plist

    xcrun simctl install <iPhone 17, iOS 27.2 UDID> HelloSwift.app   (simulator Debug build)
    xcrun simctl launch  <UDID> dev.pommelabs.conformance.HelloSwift
    xcrun simctl io <UDID> screenshot sim-screenshot.png              (5 s after launch)

`$HS` was a scratch folder on the Mac. I added `CODE_SIGNING_ALLOWED=NO` to
the simulator build as well.

Both builds succeeded. The only warnings were "All interface orientations
must be supported unless the app requires full screen" and, from
appintentsmetadataprocessor, "Metadata extraction skipped, no
AppIntents.framework dependency found".

Notes:

- The device app is just `HelloSwift`, `Info.plist` and `PkgInfo`. It has no
  `Frameworks/` folder and embeds no `libswift*.dylib`. The CopySwiftLibs step
  ran (see device-swiftc-commands.txt) but copied nothing: with a deployment
  target of iOS 15.0 the Swift runtime comes from the OS, from
  `/usr/lib/swift/`.
- The device binary is arm64 only, minos 15.0, sdk 27.2. Its LC_RPATHs are
  `/usr/lib/swift` and `@executable_path/Frameworks`.
- In the Debug simulator build, the code lives in `HelloSwift.debug.dylib`
  (Xcode's debug-dylib layout). `HelloSwift` is a small stub that links
  `@rpath/HelloSwift.debug.dylib` and libSystem. The app also contains
  `__preview.dylib`. Both binaries are universal (x86_64 and arm64).
  sim-otool-L.txt and sim-imports.txt cover the stub and the debug dylib.
- Swift libraries linked from `/usr/lib/swift`: libswiftCore,
  libswiftFoundation and libswiftUIKit are strong. libswiftObjectiveC is
  strong in the simulator debug dylib but weak in the device binary. The
  others (CoreFoundation, CoreImage, CoreLocation, Darwin, Dispatch, Metal,
  OSLog, QuartzCore, Spatial, UniformTypeIdentifiers, XPC, os, simd) are
  weak, pulled in by autolinking.
- The simulator build launched and showed "Hello from Swift" over
  "Swift + UIKit" on a white background (sim-screenshot.png).
