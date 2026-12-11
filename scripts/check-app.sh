#!/bin/sh
# Builds one conformance app the way a CI system or developer would, using
# whatever xcodebuild is on PATH (banane's, or Xcode's on a Mac), then checks
# the exported .ipa against the app's app.json.
#
# Usage: scripts/check-app.sh apps/<name> [output-dir]
#
# With CHECK_APP_PREPARE_ONLY=1 it stops after the steps that generate the
# project (npm ci, pod install, expo prebuild and so on), before building.
#
# With CHECK_APP_VARIANT=<name> it builds one of the app's "variants" from
# app.json instead of the project's own settings: an iOS deployment target
# and set of architectures, such as iOS 10 for armv7 and arm64. The built
# executable must have exactly those slices, each with that minimum iOS.
set -eu
app_dir=$(cd "$1" && pwd)
scripts_dir=$(cd "$(dirname "$0")" && pwd)
out=${2:-$(mktemp -d)}
mkdir -p "$out"
out=$(cd "$out" && pwd)

# Paths go to Python as arguments, not inside its code: on Windows, Git Bash
# rewrites /c/... arguments to C:/... for native programs, but not code.
json() { python3 -c "import json,sys; d=json.load(open(sys.argv[2])); print(eval(sys.argv[1]))" "$1" "$app_dir/app.json"; }
# Either a project or (for CocoaPods apps) a workspace.
container=$(json '"-workspace " + d["workspace"] if "workspace" in d else "-project " + d["project"]')
# CocoaPods apps: true (the Podfile is in the app's folder) or the folder
# holding it, relative to the app.
pods=$(json 'd.get("pods", False)')
# Apps with a package.json that isn't React Native's or Expo's own step
# (React Native 0.63 and Expo SDK 40 bare apps): the folder holding it.
npm_app=$(json 'd.get("npm", "")')
# The Node major version the app's own tools need, when today's Node breaks
# them (Metro 0.59 hashes with MD4, which Node 17 and later lack): npm's
# `node` package of that version runs the app's tools (pod install's
# autolinking, the bundle phase). npm itself stays the one on PATH.
node_version=$(json 'd.get("node_version", "")')
# React Native apps: the directory holding package.json, relative to the app.
react_native=$(json 'd.get("react_native", "")')
# Flutter apps: the directory holding pubspec.yaml, relative to the app.
flutter_app=$(json 'd.get("flutter", "")')
# Expo apps: the directory holding package.json, relative to the app.
expo_app=$(json 'd.get("expo", "")')
# Godot apps: the directory holding project.godot, relative to the app.
godot_app=$(json 'd.get("godot", "")')
# Apps built from an upstream repository: {"git": URL, "rev": COMMIT}, checked
# out into upstream/ (not committed), and a script run there first.
upstream_git=$(json 'd.get("upstream", {}).get("git", "")')
upstream_rev=$(json 'd.get("upstream", {}).get("rev", "")')
prepare=$(json 'd.get("prepare", "")')
scheme=$(json 'd["scheme"]')
configuration=$(json 'd.get("configuration", "Release")')
bundle_id=$(json 'd["expect"]["bundle_identifier"]')
executable=$(json 'd["expect"]["executable"]')
variant=${CHECK_APP_VARIANT:-}
if [ -n "$variant" ]; then
  pick='[x for x in d.get("variants", []) if x["name"] == "'"$variant"'"]'
  [ "$(json "len($pick)")" = 1 ] || { echo "FAIL: $(basename "$app_dir") has no variant $variant" >&2; exit 1; }
  archs=$(json "' '.join($pick[0]['archs'])")
  deployment_target=$(json "$pick[0]['deployment_target']")
else
  archs=arm64
  deployment_target=$(json 'd["expect"].get("deployment_target", "")')
fi

cat > "$out/ExportOptions.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict><key>method</key><string>debugging</string></dict></plist>
PLIST

# react-native-xcode.sh defaults to the macOS hermesc; use this host's.
use_host_hermesc() {
  local h="$app_dir/$1/node_modules/hermes-compiler/hermesc"
  case "$(uname -s)" in
    Linux) export HERMES_CLI_PATH="$h/linux64-bin/hermesc" ;;
    MINGW* | MSYS* | CYGWIN*)
      export HERMES_CLI_PATH="$h/win64-bin/hermesc.exe"
      # The bundle step runs its config command with Node's execSync, which
      # is cmd.exe on Windows; the script's default single-quotes its paths.
      export CONFIG_CMD="\"$(cygpath -w "$(command -v node)")\" \"$(cygpath -w "$app_dir/$1/node_modules/react-native/cli.js")\" config"
      ;;
  esac
}

# Apps made with an older Xcode ("xcode" in app.json) build with banane as
# they are, but Apple's xcodebuild only checks those its own major version
# supports (README: Xcode versions).
app_xcode=$(json 'd.get("xcode", "")')
if [ -n "$app_xcode" ] && ! xcodebuild -version 2>/dev/null | grep -q banane &&
  ! "$scripts_dir/xcode-supports.sh" "$app_xcode" build; then
  echo "SKIP: $(basename "$app_dir") is an Xcode $app_xcode project, which $(xcodebuild -version | head -n 1) doesn't build"
  exit 0
fi

cd "$app_dir"
if [ -n "$upstream_git" ]; then
  if [ "$(git -C upstream rev-parse HEAD 2>/dev/null || true)" != "$upstream_rev" ]; then
    rm -rf upstream && git init -q upstream &&
      git -C upstream fetch -q --depth 1 "$upstream_git" "$upstream_rev" &&
      git -C upstream checkout -q FETCH_HEAD
  fi
fi
if [ -n "$prepare" ]; then
  prepare_dir=.
  [ -z "$upstream_git" ] || prepare_dir=upstream
  (cd "$prepare_dir" && sh "$app_dir/$prepare")
fi
if [ -n "$npm_app" ]; then
  # Old React Native's peer ranges don't all agree; npm 7+ rejects them.
  (cd "$npm_app" && npm ci --legacy-peer-deps)
fi
if [ -n "$node_version" ]; then
  node_dir="${XDG_CACHE_HOME:-$HOME/.cache}/conformance/node-$node_version"
  if [ ! -x "$node_dir/node_modules/.bin/node" ] && [ ! -f "$node_dir/node_modules/.bin/node.cmd" ]; then
    npm install --silent --no-save --prefix "$node_dir" "node@$node_version"
  fi
  PATH="$node_dir/node_modules/.bin:$PATH"
  echo "Node $(node --version) for $(basename "$app_dir")"
fi
case "$pods" in
  False) ;;
  True) pod install ;;
  *) (cd "$pods" && pod install) ;;
esac
if [ -n "$react_native" ]; then
  # node_modules and ios/build (React Native's prebuilt xcframeworks, codegen
  # and autolinking packages) are not committed; recreate them.
  (cd "$react_native" && npm ci && npx react-native spm update --yes)
  use_host_hermesc "$react_native"
fi
if [ -n "$expo_app" ]; then
  # node_modules and ios/ aren't committed: `expo prebuild` writes the iOS
  # project from app.json (Expo's Continuous Native Generation), then
  # CocoaPods installs React Native's and Expo's pods.
  # The lockfile has react 19.3.0 beside react-dom 19.3.1 (from expo-router's
  # web dependencies), which npm's peer check rejects though iOS never loads
  # react-dom.
  prebuild="npx expo"
  case "$(uname -s)" in
    MINGW* | MSYS* | CYGWIN*)
      # By node, not npx: npx.cmd's own node runs must see the real platform.
      prebuild="node --require $(cygpath -w "$scripts_dir/expo-prebuild-on-windows.cjs") node_modules/expo/bin/cli"
      ;;
  esac
  # shellcheck disable=SC2086 # $prebuild is a command and its arguments
  (cd "$expo_app" && npm ci --legacy-peer-deps &&
    $prebuild prebuild --platform ios --clean --no-install)
  if [ "$(uname -s)" != Darwin ]; then
    # Expo reads its prebuilt modules' Info.plists out of their tarballs
    # with bsdtar's member globs; GNU tar needs --wildcards to match them,
    # or every Expo module is built from source instead.
    export TAR_OPTIONS="--wildcards${TAR_OPTIONS:+ $TAR_OPTIONS}"
  fi
  (cd "$expo_app/ios" && pod install)
  use_host_hermesc "$expo_app"
  if [ -n "${HERMES_CLI_PATH:-}" ]; then
    # The Pods xcconfig sets HERMES_CLI_PATH to the macOS hermesc, and a
    # build setting wins over the environment. The bundle phase sources
    # ios/.xcode.env.local last, so the host's hermesc goes there.
    printf 'export HERMES_CLI_PATH="%s"\n' "$HERMES_CLI_PATH" > "$expo_app/ios/.xcode.env.local"
  fi
  if [ "$(uname -s)" != Darwin ]; then
    # Lets the "[Expo] Configure project" phase scan for @ExpoModule classes.
    expo_scan="$scripts_dir/expo-scan-modules-off-macos.cjs"
    case "$(uname -s)" in MINGW* | MSYS* | CYGWIN*) expo_scan=$(cygpath -w "$expo_scan") ;; esac
    export NODE_OPTIONS="--require \"$expo_scan\"${NODE_OPTIONS:+ $NODE_OPTIONS}"
  fi
fi
if [ -n "$flutter_app" ]; then
  # Writes ios/Flutter/Generated.xcconfig (FLUTTER_ROOT and so on) and
  # GeneratedPluginRegistrant, which aren't committed.
  (cd "$flutter_app" && flutter pub get)
  # Apps with plugins: CocoaPods installs them from the .symlinks that
  # `flutter pub get` writes, so it runs after it.
  if [ -f "$flutter_app/ios/Podfile" ]; then
    (cd "$flutter_app/ios" && pod install)
  fi
  if [ "$(uname -s)" != Darwin ]; then
    # Release builds compile Dart with gen_snapshot, which Flutter ships
    # for macOS only. banane's scripts/flutter-gen-snapshot.sh builds one.
    flutter_root=$(cd "$(dirname "$(readlink -f "$(command -v flutter)")")/.." && pwd)
    gs="$flutter_root/bin/cache/artifacts/engine/ios-release/gen_snapshot_arm64"
    if [ ! -f "$gs" ] || ! "$gs" --version >/dev/null 2>&1; then
      echo "FAIL: $gs doesn't run on this host; build one with banane's scripts/flutter-gen-snapshot.sh" >&2
      exit 1
    fi
  fi
fi
if [ -n "$godot_app" ]; then
  # The Xcode project and the engine's XCFrameworks aren't committed:
  # Godot's iOS export writes them (export_project_only, so it stops before
  # building, as it must off macOS). It needs Godot's iOS export template
  # installed; the .ipa name names the Xcode project. GODOT names the editor binary when it isn't `godot`.
  godot=${GODOT:-godot}
  (cd "$godot_app" && rm -rf ios && mkdir ios &&
    "$godot" --headless --path . --import &&
    "$godot" --headless --path . --export-release iOS ios/HelloGodot.ipa)
  [ -d "$(json 'd["project"]')" ] || { echo "FAIL: Godot's export wrote no Xcode project" >&2; exit 1; }
fi
# capture-simulator.sh builds for the Simulator itself, after these steps.
[ "${CHECK_APP_PREPARE_ONLY:-}" = 1 ] && exit 0
set --
if [ -n "$variant" ]; then
  set -- ARCHS="$archs" ONLY_ACTIVE_ARCH=NO IPHONEOS_DEPLOYMENT_TARGET="$deployment_target"
fi
# shellcheck disable=SC2086 # $container is "-project X" or "-workspace X"
xcodebuild $container -scheme "$scheme" -configuration "$configuration" \
  -sdk iphoneos -destination generic/platform=iOS \
  -archivePath "$out/$scheme.xcarchive" \
  CODE_SIGN_IDENTITY=- CODE_SIGNING_REQUIRED=NO "$@" \
  archive
rm -rf "$out/export"
xcodebuild -exportArchive -archivePath "$out/$scheme.xcarchive" \
  -exportPath "$out/export" -exportOptionsPlist "$out/ExportOptions.plist"

# Export names the .ipa after the app's product, which isn't always the
# scheme (Firefox's Fennec scheme builds Client.app).
ipa=$(ls "$out/export/"*.ipa 2>/dev/null | head -n 1)
[ -n "$ipa" ] && [ -f "$ipa" ] || { echo "FAIL: no .ipa in $out/export" >&2; exit 1; }
rm -rf "$out/unzipped" && mkdir "$out/unzipped" && python3 -m zipfile -e "$ipa" "$out/unzipped"
appdir="$out/unzipped/Payload/$executable.app"
# One name a line: names may have spaces (UTM SE's executable is "UTM SE").
# Python ends lines with CRLF on Windows, so drop the CR. Read from a file,
# not a pipe, so that exit leaves the script, not a subshell.
json 'chr(10).join(d["expect"]["files"])' > "$out/expected-files"
cr=$(printf '\r')
while IFS= read -r f; do
  f=${f%"$cr"}
  [ -e "$appdir/$f" ] || { echo "FAIL: $f missing from the app bundle" >&2; exit 1; }
done < "$out/expected-files"
got=$(python3 -c "import plistlib,sys; print(plistlib.load(open(sys.argv[1],'rb'))['CFBundleIdentifier'])" "$appdir/Info.plist")
[ "$got" = "$bundle_id" ] || { echo "FAIL: bundle identifier $got, expected $bundle_id" >&2; exit 1; }
# iOS 27 terminates apps that don't adopt the scene life cycle.
python3 -c "import plistlib,sys; sys.exit('UIApplicationSceneManifest' not in plistlib.load(open(sys.argv[1],'rb')))" "$appdir/Info.plist" ||
  { echo "FAIL: Info.plist has no UIApplicationSceneManifest" >&2; exit 1; }
min_sdk=$(json 'd["expect"].get("min_sdk", "27.0")')
python3 - "$appdir/$executable" "$min_sdk" "$archs" "$deployment_target" <<'PY'
import struct, sys
data = open(sys.argv[1], 'rb').read()
min_sdk = tuple(int(x) for x in sys.argv[2].split('.'))
want_archs = sys.argv[3].split()
want_min = tuple(int(x) for x in sys.argv[4].split('.')) if sys.argv[4] else None
def ver(v): return (v >> 16, (v >> 8) & 0xff)
CPU = {(12, 9): 'armv7', (12, 6): 'armv6', (0x0100000c, 0): 'arm64'}
# A universal binary (several architectures) or a single slice.
if struct.unpack_from('>I', data, 0)[0] == 0xcafebabe:
    n = struct.unpack_from('>I', data, 4)[0]
    slices = []
    for i in range(n):
        _, _, off, size, _ = struct.unpack_from('>5I', data, 8 + 20 * i)
        slices.append(data[off:off + size])
else:
    slices = [data]
have = []
for macho in slices:
    magic, cputype, subtype = struct.unpack_from('<III', macho, 0)
    assert magic in (0xfeedface, 0xfeedfacf), 'not a Mach-O'
    arch = CPU.get((cputype, subtype if cputype == 12 else 0), f'cpu {cputype:#x}/{subtype}')
    have.append(arch)
    ncmds = struct.unpack_from('<I', macho, 16)[0]
    off = 32 if magic == 0xfeedfacf else 28
    cmds, rpaths, minos = set(), [], None
    for _ in range(ncmds):
        cmd, size = struct.unpack_from('<II', macho, off)
        cmds.add(cmd)
        if cmd == 0x32:  # LC_BUILD_VERSION
            platform, minos, sdk = struct.unpack_from('<III', macho, off + 8)
            assert platform == 2, f'{arch}: platform {platform}, expected iOS (2)'
        if cmd == 0x25:  # LC_VERSION_MIN_IPHONEOS, before iOS 12
            minos, sdk = struct.unpack_from('<II', macho, off + 8)
        if cmd == 0x8000001c:  # LC_RPATH
            name_off = struct.unpack_from('<I', macho, off + 8)[0]
            rpaths.append(macho[off + name_off:off + size].split(b'\0')[0])
        off += size
    assert minos is not None, f'{arch}: no LC_BUILD_VERSION or LC_VERSION_MIN_IPHONEOS'
    # Frameworks change behaviour based on the SDK an app was built against.
    assert ver(sdk) >= min_sdk, f'{arch}: built against SDK {ver(sdk)}, expected {min_sdk} or later'
    assert ver(sdk) >= ver(minos), f'{arch}: SDK older than the deployment target'
    if want_min:
        assert ver(minos) == want_min, f'{arch}: minimum iOS {ver(minos)}, expected {want_min}'
    assert 0x1d in cmds, f'{arch}: no code signature'
    # Newer dyld refuses to launch binaries with a duplicate LC_RPATH.
    assert len(rpaths) == len(set(rpaths)), f'{arch}: duplicate LC_RPATH: {rpaths}'
assert have == want_archs, f'architectures {have}, expected {want_archs}'
PY
echo "PASS: $(basename "$app_dir")${variant:+ ($variant)} -> $ipa"
