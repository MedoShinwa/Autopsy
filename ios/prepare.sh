#!/bin/sh
# Makes the source of the Autopsy browser: Firefox for iOS at a fixed commit, with the changes in this folder.
#
#   sh ios/prepare.sh                      into ios/build/browser, with Firefox from GitHub
#   sh ios/prepare.sh DIR                  into DIR
#   sh ios/prepare.sh DIR firefox-ios.zip  from a copy you already have, a zip or a folder
set -eu
COMMIT=d80c53762079ddc669e48fe7715b6375b3be6c25
here=$(cd "$(dirname "$0")" && pwd)
dir=${1:-$here/build/browser}
copy=${2:-}

if [ -e "$dir" ] && [ -n "$(ls -A "$dir")" ]; then
  echo "$dir is not empty. Give another folder, or remove it first." >&2
  exit 1
fi
mkdir -p "$dir"
dir=$(cd "$dir" && pwd)

git -C "$dir" init -q
if [ -z "$copy" ]; then
  echo "Getting Firefox for iOS (about 150 MB)"
  git -C "$dir" fetch -q --depth 1 https://github.com/mozilla-mobile/firefox-ios.git "$COMMIT"
  git -C "$dir" checkout -q FETCH_HEAD
else
  case $copy in
    *.zip)
      # GitHub's zip has one folder inside, and names its commit in the comment.
      found=$(unzip -z "$copy" | tail -1)
      [ "$found" = "$COMMIT" ] || echo "This zip is commit $found, not $COMMIT. The changes may not fit." >&2
      unzip -q "$copy" -d "$dir/.unpacked"
      for part in "$dir"/.unpacked/*; do from=$part; done
      ;;
    *) from=$(cd "$copy" && pwd) ;;
  esac
  (cd "$from" && tar --exclude ./.git -cf - .) | tar -xf - -C "$dir"
  rm -rf "$dir/.unpacked"
fi

echo "Applying the changes"
git -C "$dir" apply --whitespace=nowarn "$here/autopsy.patch"
(cd "$here/files" && tar -cf - .) | tar -xf - -C "$dir"

# As one commit, so that later changes are easy to see. ios/save.sh turns them back into the patch.
git -C "$dir" add -A -f
git -C "$dir" -c user.name=Autopsy -c user.email=autopsy@localhost -c core.hooksPath=/dev/null commit -q -m "Autopsy browser"
echo "Ready: $dir"
