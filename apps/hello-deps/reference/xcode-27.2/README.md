# hello-deps: Xcode 27.2 (27B52) reference

Black-box outputs from building this app with Xcode 27.2, build 27B52,
using CocoaPods 1.17.0 from Homebrew. Only outputs from this app's own inputs
are included. In these files, `$DERIVED_DATA`, `$SRCROOT` and `$HD` stand for
local paths, and `~` for the home directory.

Commands, run in `apps/hello-deps`:

    pod install
    xcodebuild -workspace HelloDeps.xcworkspace -scheme HelloDeps -configuration Release \
      -destination generic/platform=iOS -derivedDataPath $HD/dd-device CODE_SIGNING_ALLOWED=NO build
    xcodebuild -workspace HelloDeps.xcworkspace -scheme HelloDeps -configuration Release \
      -destination 'generic/platform=iOS Simulator' -derivedDataPath $HD/dd-sim CODE_SIGNING_ALLOWED=NO build
    xcodebuild -dumpPIF pif.json -workspace HelloDeps.xcworkspace

`pod install` changed no tracked files. Both builds succeeded, with the usual
orientation warning and "Metadata extraction skipped, no AppIntents.framework
dependency found".

Files:

- `pif.json`: the workspace PIF, covering HelloDeps, Pods and the
  swift-collections package.
- `build-request-device.json` and `build-request-sim.json`: what the build
  service received.
- `device-imports.txt` and `sim-imports.txt`: `xcrun dyld_info -imports`
  output for the app binary. The simulator binary is universal (x86_64 and
  arm64), so its counts are doubled.
- `device-otool-L.txt` and `device-app-files.txt`.
- `device-ld-commands.txt`: the Ld steps (the app, DequeModule.o,
  InternalCollectionsUtilities.o), the Libtool steps (libPLGreeting.a,
  libPods-HelloDeps.a), and the file lists they reference.

Observations:

- The app links no extra dylibs. PLGreeting comes in statically, through
  libPods-HelloDeps.a and libPLGreeting.a. DequeModule and
  InternalCollectionsUtilities are built as relocatable objects (`.o` products)
  and linked into the executable.
- The .app holds only `HelloDeps`, `Info.plist` and `PkgInfo`: no Frameworks/
  folder and no embedded Swift libraries.
- Compared with hello-swift, the device binary also links CoreFoundation, and
  libswiftObjectiveC becomes a weak link.
- Xcode left the committed `Package.resolved` unchanged, so it isn't repeated
  here.
