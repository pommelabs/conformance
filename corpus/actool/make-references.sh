#!/bin/sh
# Compiles each catalog and icon here with Xcode's actool into
# reference/xcode-<version>/<name>/, and records assetutil's description of
# the Assets.car it writes. Run on a Mac with Xcode; failures go to
# reference/xcode-<version>/failures.txt.
set -u
here=$(cd "$(dirname "$0")" && pwd)
version=$(xcodebuild -version | head -n 1 | awk '{print $2}')
out="$here/reference/xcode-$version"
mkdir -p "$out"
rm -f "$out/failures.txt"
compile() { # name, extra args, inputs...
  name=$1; shift; extra=$1; shift
  dest="$out/$name"
  rm -rf "$dest"; mkdir -p "$dest"
  # shellcheck disable=SC2086
  if xcrun actool --compile "$dest" --platform iphoneos \
      --minimum-deployment-target 15.0 --target-device iphone --target-device ipad \
      --output-partial-info-plist "$dest/partial.plist" \
      --output-format human-readable-text --errors --warnings --notices \
      $extra "$@" > "$dest/actool.raw" 2>&1; then
    [ -f "$dest/Assets.car" ] && xcrun assetutil --info "$dest/Assets.car" > "$dest/Assets.car.json"
  else
    echo "$name" >> "$out/failures.txt"
  fi
  # Keep the log free of this machine's paths and of NSLog timestamps.
  grep -v '^[0-9]\{4\}-[0-9][0-9]-[0-9][0-9] ' "$dest/actool.raw" |
    sed "s|file://$here/||g; s|$here/||g" > "$dest/actool.txt"
  rm -f "$dest/actool.raw"
}
compile Plain "--app-icon Plain" "$here/Plain.icon"
compile Symbols "" "$here/Symbols.xcassets"
