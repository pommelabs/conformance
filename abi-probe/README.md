# abi-probe

Measures the C and POSIX ABI an iOS SDK presents (type sizes and which C type
each typedef names, struct member offsets, integer constants and the bytes of
initializer macros) for arm64 iOS, arm64 simulator and x86_64 simulator.

It only compiles. `probe.py` generates one C file from `spec.py`, compiles it
to assembly and reads the values back from the data directives, so it needs
no device or simulator. The output is numbers only; nothing from an SDK's
headers is copied into it.

cerise uses the reference measured from Apple's SDK on the Mac as the ABI
contract for its clean-room C headers: every value cerise declares must match,
and `probe.py diff` lists what doesn't.

```sh
# On the Mac (reference):
python3 abi-probe/probe.py measure --clang "xcrun clang" \
  --sdk "$(xcrun --sdk iphoneos --show-sdk-path)" \
  --sim-sdk "$(xcrun --sdk iphonesimulator --show-sdk-path)" \
  --out abi-probe/reference/xcode-27.2.json

# Against cerise:
python3 abi-probe/probe.py measure --clang clang \
  --sdk ../cerise/sdk/iPhoneOS.sdk --sim-sdk ../cerise/sdk/iPhoneSimulator.sdk \
  --out /tmp/cerise-abi.json
python3 abi-probe/probe.py diff abi-probe/reference/xcode-27.2.json /tmp/cerise-abi.json
```

Names come from the C standard, POSIX and public man pages. Add a name to
`spec.py` when a header needs it, then remeasure on the Mac.

## Frameworks

`spec_apple.py` lists Foundation, UIKit, QuartzCore, CoreGraphics and
CoreFoundation names from Apple's public API documentation (enum cases,
option flags, struct layouts, extern constants), compiled as Objective-C:

```sh
python3 abi-probe/probe.py --spec spec_apple measure --clang "xcrun clang" \
  --sdk "$(xcrun --sdk iphoneos --show-sdk-path)" \
  --sim-sdk "$(xcrun --sdk iphonesimulator --show-sdk-path)" \
  --out abi-probe/reference/xcode-27.2-apple.json
```
