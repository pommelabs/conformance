# utm-se

[UTM](https://github.com/utmapp/UTM) SE at its v5.0.9-2 tag: QEMU virtual
machines on iOS without JIT, through QEMU's TCI interpreter. pomme has no
JIT either, so this is the UTM build it can run. `check-app.sh` fetches UTM
into `upstream/`, and `prepare.sh` downloads UTM's prebuilt
`Sysroot-ios-tci-arm64` from UTM's own CI run (see the script for when that
artifact expires). The FreeDOS goal: boot the FreeDOS 1.4 LiveCD in UTM SE
under pomme (`make-freedos-vm.sh` writes the VM).

## Status (11 December 2026, banane 65803b3, cerise 9bf7a25, pomme 776582f)

It doesn't build with banane yet, and UTM's own CI build doesn't get to its
first frame in pomme, so FreeDOS hasn't started. Nothing in UTM is changed or
left out to get further; the gaps are below.

### banane

- `platformFilters = (xros, )`, the list form in project.pbxproj, isn't
  honoured, so visionOS's `UTMApp.swift` is built for iOS too (`filename
  "UTMApp.swift" used twice`). The single `platformFilter = ios` form works.
- No Metal shader compiler: CocoaSpice's `CSShaders.metal` stops with
  `cannot execute tool 'metal'`.

### cerise SDK

- Foundation: `NSPipe` and `NSFileHandle.readabilityHandler`;
  `NSXPCConnection`, `NSXPCInterface` and `NSXPCConnectionInvalid`;
  `-[NSURL bookmarkDataWithOptions:includingResourceValuesForKeys:relativeToURL:error:]`;
  `-[NSDictionary writeToFile:atomically:]`;
  `NSFoundationVersionNumber_iOS_6_0` to `_iOS_8_0`.
- Metal: `MTLSamplerMinMagFilter`. No `MetalKit` or `simd` module.
- Network's Swift overlay: `NWConnection`, `NWListener`, `NWBrowser`,
  `NWParameters`, `NWTXTRecord`, `NWProtocolFramer`, `NWProtocolTLS.Metadata`
  and `definition`, `sec_protocol_metadata_t`, `kDNSServiceErr_PolicyDenied`.
- No `RealityKit` or `ExtensionFoundation` module.
- UIKit's Swift 4 names (IQKeyboardManager is a swift-tools 4.0 package):
  `Notification.Name.UIKeyboardWillShow`, `UIControlState` and the like need
  UIKit.apinotes' `SwiftVersions: 4` entries. Also
  `UIVibrancyEffect(blurEffect:)`, `UIBlurEffect(style:)` labels and
  `setBackButtonBackgroundVerticalPositionAdjustment`.
- libc: no `<err.h>`; `copyfile.h` needs ptrcheck.h's `__unsafe_indexable`;
  `S_IFREG`, `S_IFDIR` and `S_IFLNK` are ambiguous in Swift (declared twice).

### Running UTM's own build in pomme

UTM's signed CI build (`UTM-SE-signed.ipa`, same run) shows the runtime
gaps while the banane build is blocked:

- cerise runtime: no `stpcpy`. With that added, the Swift runtime aborts
  (`Failed to look up symbolic reference … missing weak symbol`) on SwiftUI's
  `Scene.commands(content:)`, which cerise's SwiftUI doesn't export. That is
  what stops the app before its VM list, and so before FreeDOS.
- 1,264 missing symbols in all, among them libswiftCore's SIMD types, CGFloat
  metadata in libswiftCoreGraphics, libz (73), libSystem (223), Network
  (99), StoreKit (59), CoreText (14), AudioUnit (13), sec_protocol (11),
  libresolv, sqlite3, libcompression, bz2 and IOSurface lookups.
- pomme: missing weak imports aren't written to `--gaps`, and 661 binds
  inside the sysroot's frameworks (gcrypt's `__gcry_*` and others) are
  reported as "imported from an unknown library", which looks like
  flat-namespace or dynamic-lookup binds pomme's loader doesn't resolve.
