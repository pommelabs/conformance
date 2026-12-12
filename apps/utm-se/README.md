# utm-se

[UTM](https://github.com/utmapp/UTM) SE at its v5.0.9-2 tag: QEMU virtual
machines on iOS without JIT, through QEMU's TCI interpreter. pomme has no
JIT either, so this is the UTM build it can run. `check-app.sh` fetches UTM
into `upstream/`, and `prepare.sh` downloads UTM's prebuilt
`Sysroot-ios-tci-arm64` from UTM's own CI run (see the script for when that
artifact expires). The FreeDOS goal: boot the FreeDOS 1.4 LiveCD in UTM SE
under pomme (`make-freedos-vm.sh` writes the VM).

## Status (12 December 2026): FreeDOS boots

The banane-built `UTM SE.ipa` (banane b0edcd1) runs in pomme (13d0e2d) on
cerise f45d842 and boots the FreeDOS 1.4 LiveCD to its welcome text. A
6,000-frame run (`pomme run "UTM SE.ipa" --frames 6000` with taps on the VM
and its Run button) ends cleanly after 73.6 billion app instructions, in 7
min 49 s on an M1 Mac mini (peak memory 5.1 GB). The last screenshot shows
UTM's toolbar over the VM display, which shows FreeDOS's text-mode screen
(the lines naming `CONFIG.SYS` and `AUTOEXEC.BAT`, and how to run `SETUP`).

What it took, after the build below:

- cerise: in-process Unix-domain sockets with descriptor passing
  (QEMU's QMP and SPICE sockets), real `pthread_rwlock`s, relative
  `fileURLWithPath:` URLs, zlib, `CGImageCreate` and data providers
  (cerise #277 to #281); SwiftUI `@EnvironmentObject` updates and
  MetalKit's `MTKView` (#282); `UIInputView`, Metal libraries from a
  bundle and MetalKit's texture loader keys (#283); pipeline buffer
  descriptors (#284); GameController with no controllers, and pencil and
  pointer interactions (#285); SwiftUI geometry effects (#286); and Metal
  varyings linked by name, as Apple's compiler names them (#288).
- pomme: Apple's JIT write-protect register and thread backtraces (#84).

Still open:

- The guest screen is drawn far larger than the view, so only the middle
  of each 80-column line shows: CocoaSpice's renderer scale or the
  drawable size is off.
- The toolbar's labels wrap a letter or two per line, and its symbols are
  placeholder rings.
- Speed: pomme interprets arm64 and QEMU's TCI interprets x86 inside it,
  so the boot takes minutes. A JIT in pomme would help most.
- CocoaSpice's shaders run on cerise's shader interpreter: their `bool`
  varying stops the GPU translation.
- About 830 missing symbols remain in `--gaps` (most are libgcrypt's
  internal `__gcry_*` binds pomme reports as from an unknown library), but
  none stops the boot.

## Earlier status (11 December 2026, banane b0edcd1, cerise d8381b2)

UTM SE builds with banane: it archives and exports `UTM SE.ipa` (224 MB, an
arm64 executable with a minimum OS of 15.0, signed ad hoc) on a Mac with no
change to UTM. banane reports no missing symbols. Nobody has run this build
in pomme yet, so FreeDOS hasn't started.

Getting there took these changes:

- banane: `#Predicate`, `#Expression` and TipKit's `#Rule` macros
  (banane #74), plus the earlier `platformFilters` and Metal fixes.
- cerise: SwiftUI, AppIntents, StoreKit 2 (`_StoreKit_SwiftUI`
  cross-import), TipKit, Foundation, UIKit, Network, os and libc gaps
  (cerise #256 to #258), GameController's `GCMouse` and system gesture
  states (#259), and AudioToolbox's audio unit listener and parameter
  functions, which GStreamer's Core Audio sink needs (#260).

Open questions for this build:

- The Swift runtime dylibs come from the swift.org toolchain at version
  16.0.0, so the linker warns they are newer than the 15.0 target, and
  `libswiftCore` is linked with current version 0.0.0.
- `-framework CoreAudioTypes` is auto-linked but cerise has no
  CoreAudioTypes binary (a warning only).
- The export step still runs Xcode's `embeddedBinaryValidationUtility`.

### Running UTM's own build in pomme

UTM's signed CI build (`UTM-SE-signed.ipa`, same run) showed these runtime
gaps before the banane build worked (banane 65803b3, cerise 9bf7a25, pomme
776582f); some are closed since:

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
