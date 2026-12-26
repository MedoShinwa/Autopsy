#!/bin/sh
# Builds Autopsy.ipa for sideloading. Needs a Mac with Xcode 27.1 or newer, Node.js and Python 3.
#
#   sh ios/build_ipa.sh                the source is made in ios/build/browser if it isn't there yet
#   sh ios/build_ipa.sh DIR            with a folder made by prepare.sh, or the unpacked source zip
#
# The app is not signed. AltStore, SideStore or Sideloadly sign it with your Apple ID when they install it.
set -eu
[ "$(uname)" = Darwin ] || { echo "Apple's tools for iPhone apps only run on a Mac." >&2; exit 1; }
here=$(cd "$(dirname "$0")" && pwd)
dir=${1:-$here/build/browser}
[ -d "$dir/firefox-ios" ] || sh "$here/prepare.sh" "$dir"
dir=$(cd "$dir" && pwd)
out=$here/build
mkdir -p "$out"

if [ -e "$here/../package.blood" ]; then
  sh "$here/build_library.sh" "$dir" || echo "Blood could not build the search server here. Using the finished one." >&2
fi

xcodebuild -version
cd "$dir"
# Mozilla's own setup: the feature list, the scripts that run in web pages, and the tools for both.
bash ./bootstrap.sh firefox --force
[ -e firefox-ios/bin/nimbus-fml.sh ] || { echo "Mozilla's setup did not finish." >&2; exit 1; }

cd firefox-ios
xcodebuild -resolvePackageDependencies -onlyUsePackageVersionsFromResolvedFile \
  -project Client.xcodeproj -scheme Firefox -derivedDataPath "$out/derived" \
  -skipMacroValidation -skipPackagePluginValidation

echo "Building. This takes about an hour. The log is $out/xcodebuild.log"
# One file at a time instead of whole modules: that needs far less memory.
set +e
xcodebuild build \
  -project Client.xcodeproj -scheme Firefox -configuration Firefox \
  -destination 'generic/platform=iOS' -derivedDataPath "$out/derived" \
  -onlyUsePackageVersionsFromResolvedFile -skipMacroValidation -skipPackagePluginValidation \
  ARCHS=arm64 COMPILER_INDEX_STORE_ENABLE=NO VALIDATE_PRODUCT=NO \
  SWIFT_OPTIMIZATION_LEVEL=-O SWIFT_COMPILATION_MODE=singlefile \
  CODE_SIGN_IDENTITY= CODE_SIGNING_REQUIRED=NO CODE_SIGNING_ALLOWED=NO \
  > "$out/xcodebuild.log" 2>&1
code=$?
set -e
if [ $code -ne 0 ]; then
  echo "The build failed. The whole log is $out/xcodebuild.log. Its errors:" >&2
  grep -E "(error|fatal error):|^Undefined symbols|^ld: |\*\* BUILD" "$out/xcodebuild.log" | sort -u | head -60 >&2
  exit $code
fi

app=$out/derived/Build/Products/Firefox-iphoneos/Client.app
version=$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" "$app/Info.plist")
rm -rf "$out/Payload" "$out"/Autopsy-*.ipa
mkdir "$out/Payload"
cp -R "$app" "$out/Payload/Autopsy.app"
# App extensions need rights that a sideloaded app doesn't get.
rm -rf "$out/Payload/Autopsy.app/PlugIns" "$out/Payload/Autopsy.app/_CodeSignature"
(cd "$out" && zip -qry "Autopsy-$version.ipa" Payload && rm -rf Payload)
ls -lh "$out/Autopsy-$version.ipa"
