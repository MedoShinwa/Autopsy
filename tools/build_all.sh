#!/bin/sh
# Builds everything a release needs into release/VERSION/.
set -eu
cd "$(dirname "$0")/.."
VERSION=$(sed -n 's/^ *version: "\(.*\)"/\1/p' package.blood | head -1)
sh tools/build_windows.sh
sh tools/build_appimage.sh
mkdir -p "release/$VERSION"
cp dist/Autopsy.exe dist/autopsy-cli.exe dist/Autopsy-x86_64.AppImage "release/$VERSION/"
ls -l "release/$VERSION"
