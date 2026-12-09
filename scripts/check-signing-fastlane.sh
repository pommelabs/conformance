#!/bin/sh
# Builds a conformance app with fastlane (gym), signs it with the identities
# and profiles given, checks it with fastlane's verify_build and writes a
# signing summary (scripts/signing-summary.py) beside the .ipa. Runs with
# whatever xcodebuild is on PATH: banane's, or Xcode's on a Mac.
#
# Usage: scripts/check-signing-fastlane.sh APP_DIR OUT_DIR [fastlane option:value ...]
#   e.g. scripts/check-signing-fastlane.sh apps/hello-objc out/fastlane \
#          method:app-store team:AB12CD34EF bundle_id:dev.example.hello \
#          certificates:dev.p12,dist.p12 profiles:dev.mobileprovision,store.mobileprovision \
#          export_profile:"Example App Store"
#   (see signing/fastlane/Fastfile for every option; .p12 password in
#   SIGNING_P12_PASSWORD).
#
# Then compare two runs with scripts/compare-signing.py A/signing.json B/signing.json.
#
# Off macOS, fastlane needs bash as /bin/sh and xcrun at /usr/bin/xcrun
# (`banane install-tools` says how), as on a Mac.
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
app=$(cd "$1" && pwd)
mkdir -p "$2"
out=$(cd "$2" && pwd)
shift 2
export FASTLANE_SKIP_UPDATE_CHECK=1 FASTLANE_HIDE_TIMESTAMP=1 FASTLANE_OPT_OUT_USAGE=1
export LANG=${LANG:-C.UTF-8} LC_ALL=${LC_ALL:-C.UTF-8}
cd "$here/signing"
fastlane sign app:"$app" output:"$out" "$@"
ipa=$(ls "$out"/*.ipa)
python3 "$here/scripts/signing-summary.py" "$ipa" "$out/signing.json"
