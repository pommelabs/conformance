#!/bin/sh
# Takes the iOS Simulator's reference screenshots for one conformance app,
# one per screen in its screens.json, into apps/<name>/reference/simulator/.
# pomme's CI compares what pomme draws with them (pomme's
# scripts/visual-check.py), so a visual regression fails CI.
#
# Usage, on a Mac with Xcode: scripts/capture-simulator.sh apps/<name>
#
# Builds the app for the Simulator, then for each screen: launches it on a
# fresh iPhone 17 Pro in light mode with the status bar fixed at 9:41,
# waits `seconds`, taps at `taps`, swipes at `swipes`, types `type` and saves
# a screenshot. Screens with gestures need AXe (brew install
# cameroncooke/axe/axe). At the top of screens.json, "fresh": true installs
# the app again before each screen, and "documents": SCRIPT runs SCRIPT with
# the app's Documents folder before each launch, to put files there (a
# screen with "documents": false skips it).
#
# DEVICE_TYPE and RUNTIME override the Simulator device type and runtime,
# SIM_NAME names the device (default pomme-reference), and APP, a Simulator
# .app already built, skips the build.
set -eu
app_dir=$(cd "$1" && pwd)
scripts_dir=$(cd "$(dirname "$0")" && pwd)
[ "$(uname -s)" = Darwin ] || { echo "capture-simulator.sh needs a Mac with Xcode" >&2; exit 1; }
[ -f "$app_dir/screens.json" ] || { echo "no $app_dir/screens.json" >&2; exit 1; }

json() { python3 -c "import json,sys; d=json.load(open(sys.argv[2])); print(eval(sys.argv[1]))" "$1" "$app_dir/app.json"; }
app_xcode=$(json 'd.get("xcode", "")')
# A project today's Xcode can't build still runs in the Simulator once
# banane builds it: pass that build as APP.
if [ -n "$app_xcode" ] && [ -z "${APP:-}" ] && ! "$scripts_dir/xcode-supports.sh" "$app_xcode" build; then
  echo "$(basename "$app_dir") is an Xcode $app_xcode project, which today's Xcode can't build;" >&2
  echo "build it for the Simulator with banane and pass the .app as APP" >&2
  exit 1
fi
scheme=$(json 'd["scheme"]')
bundle_id=$(json 'd["expect"]["bundle_identifier"]')
device_type=${DEVICE_TYPE:-com.apple.CoreSimulator.SimDeviceType.iPhone-17-Pro}
runtime=${RUNTIME:-$(xcrun simctl list runtimes -j | python3 -c "
import json, sys
r = [r for r in json.load(sys.stdin)['runtimes'] if r['platform'] == 'iOS' and r['isAvailable']]
print(r[-1]['identifier'])")}
out=$(mktemp -d)
# CocoaPods fails with a Ruby encoding error without a UTF-8 locale.
export LANG=${LANG:-en_US.UTF-8} LC_ALL=${LC_ALL:-en_US.UTF-8}
refs="$app_dir/reference/simulator"
mkdir -p "$refs"

if [ -z "${APP:-}" ]; then
# npm ci, pod install, expo prebuild and so on, as check-app.sh does them.
CHECK_APP_PREPARE_ONLY=1 "$scripts_dir/check-app.sh" "$app_dir" "$out"
cd "$app_dir"
container=$(json '"-workspace " + d["workspace"] if "workspace" in d else "-project " + d["project"]')
# Flutter builds release and profile modes for devices only, so Flutter apps
# are captured from a debug build (which shows Flutter's DEBUG banner unless
# the app turns it off with debugShowCheckedModeBanner: false).
configuration=Release
[ "$(json 'd.get("kind", "")')" != flutter ] || configuration=Debug
# shellcheck disable=SC2086 # $container is "-project X" or "-workspace X"
xcodebuild $container -scheme "$scheme" -configuration "$configuration" \
  -sdk iphonesimulator -destination "generic/platform=iOS Simulator" \
  -derivedDataPath "$out/dd" CODE_SIGNING_ALLOWED=NO build
app=$(find "$out/dd/Build/Products" -maxdepth 2 -name '*.app' -path '*iphonesimulator*' | head -n 1)
[ -n "$app" ] || { echo "FAIL: the Simulator build wrote no .app" >&2; exit 1; }
else
  app=$(cd "$APP" && pwd)
  cd "$app_dir"
fi

udid=$(xcrun simctl create "${SIM_NAME:-pomme-reference}" "$device_type" "$runtime")
trap 'xcrun simctl shutdown "$udid" >/dev/null 2>&1 || true; xcrun simctl delete "$udid"; rm -rf "$out"' EXIT
xcrun simctl boot "$udid"
xcrun simctl bootstatus "$udid" -b >/dev/null
xcrun simctl ui "$udid" appearance light
xcrun simctl status_bar "$udid" override --time 9:41 --batteryState charged \
  --batteryLevel 100 --wifiBars 3 --cellularMode active --cellularBars 4
xcrun simctl install "$udid" "$app"

# One line per screen: name, seconds, then its gestures in time order, each
# AT:tap:X:Y, AT:swipe:X:Y:X2:Y2 or AT:type:TEXT (TEXT URL-quoted).
python3 - "$app_dir/screens.json" <<'PY' > "$out/screens.tsv"
import json, sys, urllib.parse
for s in json.load(open(sys.argv[1]))["screens"]:
    ev = [(t.get("at", 1), f"tap:{t['x']}:{t['y']}") for t in s.get("taps", [])]
    ev += [(t.get("at", 1), f"swipe:{t['x']}:{t['y']}:{t['to'][0]}:{t['to'][1]}") for t in s.get("swipes", [])]
    ev += [(t.get("at", 1), "type:" + urllib.parse.quote(t["text"])) for t in s.get("type", [])]
    ev = " ".join(f"{at}:{e}" for at, e in sorted(ev, key=lambda e: e[0]))
    docs = "yes" if s.get("documents", True) else "no"
    print(f"{s['name']}\t{s.get('seconds', 2)}\t{docs}\t{ev}")
PY
fresh=$(python3 -c "import json,sys; print(json.load(open(sys.argv[1])).get('fresh', False))" "$app_dir/screens.json")
documents=$(python3 -c "import json,sys; print(json.load(open(sys.argv[1])).get('documents', ''))" "$app_dir/screens.json")
while IFS="$(printf '\t')" read -r name seconds docs events; do
  xcrun simctl terminate "$udid" "$bundle_id" </dev/null >/dev/null 2>&1 || true
  if [ "$fresh" = True ]; then
    xcrun simctl uninstall "$udid" "$bundle_id" </dev/null
    xcrun simctl install "$udid" "$app" </dev/null
  fi
  if [ -n "$documents" ] && [ "$docs" = yes ]; then
    data=$(xcrun simctl get_app_container "$udid" "$bundle_id" data </dev/null)
    sh "$app_dir/$documents" "$data/Documents" </dev/null
  fi
  xcrun simctl launch "$udid" "$bundle_id" </dev/null >/dev/null
  elapsed=0
  for event in $events; do
    at=${event%%:*} rest=${event#*:}
    kind=${rest%%:*} args=${rest#*:}
    sleep "$(python3 -c "print(max(0, $at - $elapsed))")"
    elapsed=$at
    command -v axe >/dev/null || { echo "FAIL: $name has gestures: install AXe (brew install cameroncooke/axe/axe)" >&2; exit 1; }
    case $kind in
      tap) axe tap -x "${args%%:*}" -y "${args#*:}" --udid "$udid" </dev/null ;;
      swipe)
        set -- $(echo "$args" | tr : ' ')
        axe swipe --start-x "$1" --start-y "$2" --end-x "$3" --end-y "$4" --udid "$udid" </dev/null ;;
      type) axe type "$(python3 -c "import sys, urllib.parse; print(urllib.parse.unquote(sys.argv[1]))" "$args")" --udid "$udid" </dev/null ;;
    esac
  done
  sleep "$(python3 -c "print(max(0, $seconds - $elapsed))")"
  xcrun simctl io "$udid" screenshot --type=png --mask=ignored "$refs/$name.png" </dev/null 2>/dev/null
  echo "captured $refs/$name.png"
done < "$out/screens.tsv"

python3 - "$refs/simulator.json" "$runtime" "$device_type" <<'PY'
import json, subprocess, sys
xcode = subprocess.run(["xcodebuild", "-version"], capture_output=True, text=True).stdout.split("\n")
json.dump({"xcode": " ".join(xcode[:2]).strip(), "runtime": sys.argv[2], "device_type": sys.argv[3]},
          open(sys.argv[1], "w"), indent=2)
open(sys.argv[1], "a").write("\n")
PY
