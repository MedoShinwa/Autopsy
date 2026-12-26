#!/bin/sh
# For work on the browser: writes the differences between Firefox and a changed copy back into this folder.
#
#   sh ios/save.sh FIREFOX CHANGED
#
# FIREFOX is the untouched source, CHANGED a folder made by prepare.sh.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
old=$(cd "$1" && pwd)
new=$(cd "$2" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
git init -q --bare "$work/git"
export GIT_DIR="$work/git" GIT_CONFIG_COUNT=2 \
  GIT_CONFIG_KEY_0=core.autocrlf GIT_CONFIG_VALUE_0=false GIT_CONFIG_KEY_1=core.quotepath GIT_CONFIG_VALUE_1=off
git config core.bare false

(cd "$old" && GIT_WORK_TREE=. git add -A -f .)
git -c user.name=x -c user.email=x@x commit -q -m Firefox
# What the build makes is left out.
(cd "$new" && GIT_WORK_TREE=. git add -A -f . ':!build' ':!node_modules' ':!firefox-ios/.venv' ':!firefox-ios/Client/Generated')

# Changed text goes into the patch, new files and pictures into files/.
changes() { git diff --cached --numstat --no-renames --diff-filter="$1" | awk -F '\t' "$2"' { print $3 }'; }
changes M '$1 != "-"' > "$work/text"
{ changes M '$1 == "-"'; changes A 1; } > "$work/files"
tr '\n' '\0' < "$work/text" | xargs -0 git diff --cached --no-renames --no-color -- > "$here/autopsy.patch"
rm -rf "$here/files"
mkdir -p "$here/files"
(cd "$new" && tar -cf - -T "$work/files") | tar -xf - -C "$here/files"
echo "$(wc -l < "$work/text") changed texts in the patch, $(wc -l < "$work/files") files"
