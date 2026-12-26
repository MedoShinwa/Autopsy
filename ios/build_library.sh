#!/bin/sh
# Builds the search server for the iPhone from the Blood source. Needs a Mac with Xcode.
#
#   sh ios/build_library.sh ios/files     for the app in ios/app
#   sh ios/build_library.sh DIR           for the browser from Firefox, in a folder made by prepare.sh
#
# Both already hold a library built from the same source, so this is only needed after changes in src/.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
to=$(cd "$1" && pwd)/firefox-ios/AutopsyServer
cd "$here/.."
sh tools/install_blood.sh
export PATH="$HOME/.blood/bin:$PATH"
blood pkg fetch
BLOOD_IOS_SDK=$(xcrun --sdk iphoneos --show-sdk-path)
export BLOOD_IOS_SDK
mkdir -p "$to/iphoneos"
blood build autopsy.phone --target ios-arm64 --emit staticlib --emit-header "$to/autopsy_phone.h" -o "$to/iphoneos/libautopsy.a"
