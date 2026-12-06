#!/bin/sh
# Does what firefox-ios's bootstrap.sh does for a Firefox build, in the
# upstream checkout (the current directory), minus its git hooks and
# swiftlint install:
# builds the user scripts (JavaScript injected into web pages) and fetches
# application-services' nimbus-fml.sh, which the "Nimbus Feature Manifest
# Generator Script" build phase runs. bootstrap.sh fetches it from
# application-services' main branch; this pins a commit.
set -eu
as_rev=20c63517519de782fc5a5187780d6aa7fa6eb334
as_scripts="https://raw.githubusercontent.com/mozilla/application-services/$as_rev/components/nimbus/ios/scripts"

# --ignore-scripts: the user scripts' webpack build needs no install scripts.
npm ci --no-audit --no-fund --ignore-scripts
npm run build

curl -sSfL "$as_scripts/nimbus-fml.sh" -o firefox-ios/bin/nimbus-fml.sh
chmod +x firefox-ios/bin/nimbus-fml.sh
[ -f firefox-ios/bin/nimbus-fml-configuration.local.sh ] ||
  curl -sSfL "$as_scripts/nimbus-fml-configuration.local.sh" -o firefox-ios/bin/nimbus-fml-configuration.local.sh

if [ "$(uname -s)" != Darwin ]; then
  # nimbus-fml.sh assumes macOS: it reads the application-services version
  # with BSD grep's \d, which GNU grep doesn't have, and unpacks only the
  # macOS nimbus-fml from a zip that also holds Linux builds.
  python3 - firefox-ios/bin/nimbus-fml.sh <<'PY'
import re, sys
path = sys.argv[1]
s = open(path).read()
s = s.replace(r'\d+\.\d+\.\d+', '[0-9]+\\.[0-9]+\\.[0-9]+')
arch = '''        ARCH=$(uname -m)
        if [[ "$(uname -s)" == Linux ]]; then
            case "$ARCH" in
                x86_64) EXE_ARCH=x86_64-unknown-linux-musl ;;
                *) EXE_ARCH=$ARCH-unknown-linux-gnu ;;
            esac
        elif [[ "$ARCH" == 'x86_64' ]]'''
s, n = re.subn(r"        ARCH=\$\(uname -m\)\n        if \[\[ \"\$ARCH\" == 'x86_64' \]\]", lambda m: arch, s)
assert n == 1, 'nimbus-fml.sh changed: no architecture check to extend'
open(path, 'w').write(s)
PY
fi
