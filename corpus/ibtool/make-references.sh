#!/bin/sh
# Compiles every corpus file with this Mac's Xcode into
# reference/xcode-<version>/. Run on a Mac from this directory.
set -e
v=$(xcodebuild -version | sed -n 's/^Xcode //p')
out=reference/xcode-$v
mkdir -p "$out"
xcrun ibtool --version > "$out/ibtool-version.txt"
rm -f "$out/failures.txt"
for f in *.storyboard *.xib; do
  name=${f%.*}
  case $f in
    *.storyboard) dest=$out/$name.storyboardc ;;
    *.xib) dest=$out/$name.nib ;;
  esac
  rm -rf "$dest"
  xcrun ibtool --errors --warnings --notices --module Corpus \
    --target-device iphone --target-device ipad \
    --minimum-deployment-target 15.0 \
    --output-format human-readable-text \
    --compile "$dest" "$f" || echo "failed: $f" >> "$out/failures.txt"
done
