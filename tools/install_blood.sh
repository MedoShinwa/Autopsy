#!/bin/sh
# Installs the Blood version this project is written for into ~/.blood.
set -eu
VERSION=0.0.22
if [ -x "$HOME/.blood/bin/blood" ] && "$HOME/.blood/bin/blood" --version | grep -q "$VERSION"; then exit 0; fi
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
curl -fsSL -o "$work/install.sh" "https://raw.githubusercontent.com/anomalyco/blood/v$VERSION/tools/install/install.sh"
sh "$work/install.sh" --version "$VERSION"
"$HOME/.blood/bin/blood" --version
