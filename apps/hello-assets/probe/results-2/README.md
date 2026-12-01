# Probe results 2: banane actool Assets.car (pixel format fixed, 88676ce)

Same method as `../results/`: the Xcode-built simulator HelloAssets.app with
Assets.car and the two loose AppIcon PNGs swapped for the probe files,
re-signed ad hoc, then run on an iPhone 17 simulator with iOS 27.2.

| | Assets-lzfse.car | Assets-uncompressed.car |
|---|---|---|
| `assetutil --info` errors | none (stderr empty) | none (stderr empty) |
| App launches and keeps running | yes | yes |
| Yellow background, "Hello, assets" | yes | yes |
| Brown circle logo | **shown** | **shown** |
| Screenshot vs `reference/xcode-27.2/simulator-screenshot.png` | identical apart from the status bar clock (2750 pixels, all inside the clock) | the same |

Remaining `assetutil` field differences from Xcode's output (sizes,
digests, timestamps and NameIdentifier ignored):

- BrandColor components: banane writes 0.784 / 0.157; Xcode's output reads
  back as 0.78399999… / 0.15700000… (float32).
- AppIcon "Icon Image" (phone and pad): Opaque is false; Xcode says true.
- Compression: Xcode used deepmap2 for Logo and lzfse for AppIcon. The lzfse
  probe uses lzfse for all images, and the uncompressed probe has no
  Compression field.
