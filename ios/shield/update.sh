#!/bin/sh
# Gets AdGuard's newest filter lists and makes lists.zip from them. Needs git, Swift, npm, python3 and zip,
# and about ten minutes the first time.
#
#   sh ios/shield/update.sh          then build the app again with ios/app/build.sh
set -eu
here=$(cd "$(dirname "$0")" && pwd)
work=${WORK:-$here/../build/shield}
mkdir -p "$work"
work=$(cd "$work" && pwd)

get() { [ -d "$work/$1" ] || git clone -q --depth 1 ${3:-} "https://github.com/AdguardTeam/$2.git" "$work/$1"; git -C "$work/$1" pull -q || true; }
get converter SafariConverterLib
get lists FiltersRegistry "--filter=blob:none --sparse"
git -C "$work/lists" sparse-checkout set platforms/ios/filters

# On Linux, Swift's library lacks one function that this program never calls.
file=$work/converter/Sources/FilterEngine/WebExtension.swift
if [ "$(uname)" = Linux ] && ! grep -q 'canImport(Darwin)' "$file"; then
  printf '\n#if !canImport(Darwin)\nimport Foundation\nextension FileManager { func containerURL(forSecurityApplicationGroupIdentifier id: String) -> URL? { nil } }\n#endif\n' >> "$file"
fi
swift build -c release --package-path "$work/converter" --product ConverterTool

mkdir -p "$work/npm"
(cd "$work/npm" && [ -e package.json ] || echo '{"private":true}' > "$work/npm/package.json"
 cd "$work/npm" && npm install --silent --ignore-scripts --no-audit --no-fund @adguard/scriptlets@3.0.1 @adguard/extended-css@2.3.0)

python3 "$here/build_shield.py" --converter "$(swift build -c release --package-path "$work/converter" --show-bin-path)/ConverterTool" \
  --registry "$work/lists" --scriptlets "$work/npm/node_modules/@adguard/scriptlets" --extended-css "$work/npm/node_modules/@adguard/extended-css" --out "$work/out"
rm -f "$here/lists.zip"
(cd "$work/out" && zip -q9X "$here/lists.zip" ads.json trackers.json sites.txt)
ls -l "$here/lists.zip"
echo "Lists from commit $(git -C "$work/lists" rev-parse --short=12 HEAD)"
