# actool corpus

Asset catalog inputs written by us, to pin down what `actool --compile`
produces for features banane doesn't yet handle. `make-references.sh` runs
Xcode's actool on a Mac and writes each output to
`reference/xcode-<version>/<name>/`, with `assetutil --info`'s JSON
description of each `Assets.car`.

- `Plain.icon`: an Icon Composer icon (Xcode 26 and later). It has an sRGB
  gradient fill and one SVG layer, and is compiled as the app icon.
- `Symbols.xcassets`: a custom symbol set (`wave`), a three-source variable
  template written following Apple's "Creating custom symbol images for
  your app".
