#!/bin/sh
# Builds Autopsy.ipa on Linux or a Mac. clang, lld, rsvg-convert, unzip and zip are enough, no Xcode and no Apple files.
#
#   sh ios/app/build.sh        writes dist/Autopsy.ipa
set -eu
cd "$(dirname "$0")"
root=../..
version=$(sed -n 's/^ *version: "\(.*\)"/\1/p' $root/package.blood | head -1)
clang=${CLANG:-clang}
lld=${LLD:-ld64.lld}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
app=$work/Payload/Autopsy.app
mkdir -p "$app"
how="-target arm64-apple-ios17.0 -fobjc-arc -fblocks -fexceptions -ffreestanding -nostdlibinc -Wall -Wno-arc-retain-cycles"

for file in *.m; do
  # First every name is looked up in its own class, then the real thing.
  "$clang" $how -DCHECK -fsyntax-only "$file"
  "$clang" $how -O2 -c "$file" -o "$work/${file%.m}.o"
done
"$lld" -arch arm64 -platform_version ios 17.0 17.0 -o "$app/Autopsy" -adhoc_codesign -headerpad 0x4000 -dead_strip \
  "$work"/*.o ../files/firefox-ios/AutopsyServer/iphoneos/libautopsy.a \
  tbd/libSystem.tbd tbd/libobjc.tbd tbd/CoreFoundation.tbd \
  -needed_library tbd/Foundation.tbd -needed_library tbd/UIKit.tbd -needed_library tbd/WebKit.tbd

sed -e "s/VERSION/$version/" -e "s/BUILD/$(date -u +%Y%m%d)/" Info.plist > "$app/Info.plist"
printf 'APPL????' > "$app/PkgInfo"
unzip -q ../shield/lists.zip -d "$app"
cp ../shield/speed.js "$app/"
cp $root/NOTICES.txt "$app/"
# iOS rounds the corners itself, so the picture is a full square.
sed 's/ rx="56"//' $root/art/icon.svg > "$work/icon.svg"
for size in 60@2x:120 60@3x:180 76@2x:152; do
  rsvg-convert -w "${size#*:}" -h "${size#*:}" -o "$app/Icon${size%:*}.png" "$work/icon.svg"
done

mkdir -p $root/dist
out=$(cd $root/dist && pwd)/Autopsy.ipa
rm -f "$out"
(cd "$work" && zip -qry -9 "$out" Payload)
ls -l "$out"
