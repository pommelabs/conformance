#!/bin/sh
# Builds the game's iOS plugins into ios/plugins/, where Godot's iOS export
# looks for them: Godot's official plugins (godot-ios-plugins: Game Center,
# in-app purchases, push notifications, iCloud and the photo picker),
# unmodified.
#
# Godot iOS plugins are static libraries compiled against the engine's own
# headers, so this fetches Godot's source at the version app.json pins (as
# the plugins' README says: the engine tag you export with), generates the
# few headers its build writes, and compiles each plugin for iOS devices with
# `xcrun clang` and the flags of the plugins' SConstruct (`target=release
# version=4.0`). Godot's export then links them into the Xcode project it
# writes.
#
# Needs git, python3 and SCons (`pip install scons`), and Xcode's tools or
# banane's. Sources are cached in $GODOT_PLUGINS_CACHE (native/.cache).
set -eu
native=$(cd "$(dirname "$0")" && pwd)
app=$(dirname "$native")
cache=${GODOT_PLUGINS_CACHE:-$native/.cache}
mkdir -p "$cache"
cache=$(cd "$cache" && pwd)
godot_version=$(python3 -c "import json,sys; print(json.load(open(sys.argv[1]))['godot_version'])" "$app/app.json")
# godotengine/godot-ios-plugins' master on 2026-07-10 (no 4.x releases are tagged).
plugins_rev=caafb2c7fbfb5c72a64f163c76449274fa49abaa
plugins="apn gamecenter icloud inappstore photo_picker"

# Fetches one commit of a repository into a directory, once.
fetch() { # url ref dir
  if [ ! -f "$3/.fetched-$2" ]; then
    rm -rf "$3" && mkdir -p "$3"
    git -C "$3" init -q
    git -C "$3" fetch -q --depth 1 "$1" "$2"
    git -C "$3" -c advice.detachedHead=false checkout -q FETCH_HEAD
    touch "$3/.fetched-$2"
  fi
}

godot="$cache/godot-$godot_version"
fetch https://github.com/godotengine/godot.git "$godot_version-stable" "$godot"
# Headers Godot's build generates, which core's headers include (their
# names change between Godot versions). They don't depend on the platform,
# so SCons builds them for the host.
gen=$(cd "$godot" && grep -rhoE '#include "core/[A-Za-z0-9_/]+[.]gen[.](h|inc)"' core --include='*.h' |
  sed 's/^#include "//; s/"$//' | sort -u)
missing=
for g in $gen; do [ -f "$godot/$g" ] || missing="$missing $g"; done
if [ -n "$missing" ]; then
  case "$(uname -s)" in
    Darwin) host=macos ;;
    MINGW* | MSYS* | CYGWIN*) host=windows ;;
    *) host=linuxbsd ;;
  esac
  # shellcheck disable=SC2086 # $missing is a list of targets
  (cd "$godot" && scons -s platform=$host target=template_release $missing)
fi

src="$cache/godot-ios-plugins"
fetch https://github.com/godotengine/godot-ios-plugins.git "$plugins_rev" "$src"

out="$app/ios/plugins"
build="$cache/build"
rm -rf "$out" "$build"
mkdir -p "$out" "$build"

# The flags of the plugins' SConstruct for `target=release version=4.0`
# (arch=arm64, device).
set -- -arch arm64 -miphoneos-version-min=12.0 -fmodules -fcxx-modules \
  -fobjc-arc -fmessage-length=0 -fno-strict-aliasing -fpascal-strings -fblocks \
  -fvisibility=hidden -fno-exceptions -Wno-ambiguous-macro -Wall -Werror=return-type \
  -stdlib=libc++ -DPTRCALL_ENABLED \
  -I"$src" -I"$godot" -I"$godot/platform/ios"
cxxflags="-std=gnu++17 -O2 -ftree-vectorize -fomit-frame-pointer -DNDEBUG -DNS_BLOCK_ASSERTIONS=1 -DVULKAN_ENABLED -DNEED_LONG_INT -DLIBYUV_DISABLE_NEON -DIOS_ENABLED -DUNIX_ENABLED -DCOREAUDIO_ENABLED"

# Compiles a plugin's sources (from directory $2) into $out/$1.xcframework.
build_plugin() { # name dir flags...
  name=$1 dir=$2
  shift 2
  objs=
  for f in "$dir"/*.cpp "$dir"/*.mm "$dir"/*.m; do
    [ -f "$f" ] || continue
    o="$build/$name/$(basename "$f").o"
    mkdir -p "$build/$name"
    case "$f" in
      *.m) xcrun --sdk iphoneos clang -std=gnu11 "$@" -c "$f" -o "$o" ;;
      # shellcheck disable=SC2086 # $cxxflags is a list of flags
      *) xcrun --sdk iphoneos clang++ $cxxflags "$@" -c "$f" -o "$o" ;;
    esac
    objs="$objs $o"
  done
  # shellcheck disable=SC2086 # $objs is a list of files
  xcrun --sdk iphoneos libtool -static -o "$build/$name/lib$name.a" $objs
  xcodebuild -create-xcframework -library "$build/$name/lib$name.a" -output "$out/$name.xcframework" >/dev/null
  echo "built ios/plugins/$name.xcframework"
}

for p in $plugins; do
  build_plugin "$p" "$src/plugins/$p" "$@"
  cp "$src/plugins/$p/$p.gdip" "$out/"
done
