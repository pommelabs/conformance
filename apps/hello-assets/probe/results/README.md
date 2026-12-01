# Probe results: banane actool Assets.car on Xcode 27.2

Tested on an iPhone 17 simulator running iOS 27.2. For each variant, the
Xcode-built simulator HelloAssets.app (reference build, Release) had its
Assets.car, AppIcon60x60@2x.png and AppIcon76x76@2x~ipad.png replaced with the
probe files. It was then re-signed with `codesign -s - --force`, installed,
and launched.

| | Assets-lzfse.car | Assets-uncompressed.car |
|---|---|---|
| `assetutil --info` | exit 0; 5 image renditions fail to load (stderr) | the same |
| App launches and keeps running | yes | yes |
| Yellow background (BrandColor) | yes | yes |
| "Hello, assets" label | yes | yes |
| Brown circle logo (Logo image) | **missing** | **missing** |
| Home screen icon | shown (brown circle on yellow) | shown |

Every image rendition fails, in both variants: the three Logo scales and the
two 1024px AppIcon images. For each one, assetutil prints "CoreUI: failed to
create an image because of a bad pixel format or failure to create an
appropriate image provider for encoding 'lzfse' / 'uncompressed'" and lists
the rendition with AssetType "Unknown". For lzfse it also prints "failed to
create image provider for 100 100 componentType 1 colorSpace (null)". The
colour renditions and the MultiSized Image AppIcon entries parse and match
the reference, apart from NameIdentifier and the rounding of the colour
components.

The home screen icon may come from the loose PNGs rather than from Assets.car,
so it doesn't show that the AppIcon renditions in the .car work.
