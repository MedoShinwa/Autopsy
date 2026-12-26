#!/bin/sh
# Makes speed.js from the source of Video Speed Controller.
#   build_speed.sh VIDEOSPEED OUT        VIDEOSPEED: a checkout of github.com/igrigorik/videospeed after "npm ci"
set -eu
here=$(cd "$(dirname "$0")" && pwd)
out=$(mktemp)
"$1/node_modules/.bin/esbuild" "$1/src/entries/inject-entry.js" --bundle --minify --format=iife --target=safari17 --legal-comments=none --outfile="$out.js" --log-level=warning
{ cat "$here/speed.head.js" "$out.js"; echo '})();'; } > "$2"
rm -f "$out" "$out.js"
node --check "$2"
