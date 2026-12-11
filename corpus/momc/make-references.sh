#!/bin/sh
# Compiles every corpus model with this Mac's Xcode into
# reference/xcode-<version>/. Run on a Mac from this directory.
set -e
v=$(xcodebuild -version | sed -n 's/^Xcode //p')
out=reference/xcode-$v
mkdir -p "$out"
# momc has no --version flag; its embedded what(1) string names its build.
what -q "$(xcrun -f momc)" > "$out/momc-version.txt"
rm -f "$out/failures.txt"
sdk=$(xcrun --sdk iphoneos --show-sdk-path)
for f in *.xcdatamodel; do
  name=${f%.*}
  dest=$out/$name.mom
  rm -rf "$dest" "$dest.xml"
  if xcrun momc --sdkroot="$sdk" --iphoneos-deployment-target 15.0 \
    "$f" "$dest"; then
    # A readable copy for checking without a Mac.
    plutil -convert xml1 -o "$dest.xml" "$dest"
  else
    echo "failed: $f" >> "$out/failures.txt"
  fi
done
