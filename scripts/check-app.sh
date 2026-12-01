#!/bin/sh
# Builds one conformance app the way a CI system or developer would, using
# whatever xcodebuild is on PATH (banane's, or Xcode's on a Mac), then checks
# the exported .ipa against the app's app.json.
#
# Usage: scripts/check-app.sh apps/<name> [output-dir]
set -eu
app_dir=$(cd "$1" && pwd)
out=${2:-$(mktemp -d)}
mkdir -p "$out"
out=$(cd "$out" && pwd)

json() { python3 -c "import json,sys; d=json.load(open('$app_dir/app.json')); print(eval(sys.argv[1]))" "$1"; }
project=$(json 'd["project"]')
scheme=$(json 'd["scheme"]')
bundle_id=$(json 'd["expect"]["bundle_identifier"]')
executable=$(json 'd["expect"]["executable"]')

cat > "$out/ExportOptions.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict><key>method</key><string>debugging</string></dict></plist>
PLIST

cd "$app_dir"
xcodebuild -project "$project" -scheme "$scheme" -configuration Release \
  -sdk iphoneos -destination generic/platform=iOS \
  -archivePath "$out/$scheme.xcarchive" \
  CODE_SIGN_IDENTITY=- CODE_SIGNING_REQUIRED=NO \
  archive
xcodebuild -exportArchive -archivePath "$out/$scheme.xcarchive" \
  -exportPath "$out/export" -exportOptionsPlist "$out/ExportOptions.plist"

ipa="$out/export/$scheme.ipa"
[ -f "$ipa" ] || { echo "FAIL: no $ipa" >&2; exit 1; }
rm -rf "$out/unzipped" && mkdir "$out/unzipped" && (cd "$out/unzipped" && unzip -q "$ipa")
appdir="$out/unzipped/Payload/$executable.app"
for f in $(json '" ".join(d["expect"]["files"])'); do
  [ -e "$appdir/$f" ] || { echo "FAIL: $f missing from the app bundle" >&2; exit 1; }
done
got=$(python3 -c "import plistlib; print(plistlib.load(open('$appdir/Info.plist','rb'))['CFBundleIdentifier'])")
[ "$got" = "$bundle_id" ] || { echo "FAIL: bundle identifier $got, expected $bundle_id" >&2; exit 1; }
python3 - "$appdir/$executable" <<'PY'
import struct, sys
data = open(sys.argv[1], 'rb').read()
magic, cputype = struct.unpack_from('<II', data, 0)
assert magic == 0xfeedfacf, 'not a 64-bit Mach-O'
assert cputype == 0x0100000c, 'not arm64'
ncmds = struct.unpack_from('<I', data, 16)[0]
off, cmds = 32, set()
for _ in range(ncmds):
    cmd, size = struct.unpack_from('<II', data, off)
    cmds.add(cmd)
    if cmd == 0x32:  # LC_BUILD_VERSION
        platform = struct.unpack_from('<I', data, off + 8)[0]
        assert platform == 2, f'platform {platform}, expected iOS (2)'
    off += size
assert 0x1d in cmds, 'no code signature'
assert 0x32 in cmds, 'no LC_BUILD_VERSION'
PY
echo "PASS: $(basename "$app_dir") -> $ipa"
