#!/usr/bin/env bash
# Builds picom from source and installs it to ~/.local/bin/picom (no sudo).
# Ubuntu 24.04 only offers picom 10.2, which has no animations and crashes with
# rounded corners + shadows. The build tools are in ../packages.txt.
#
# Usage:  ./build-picom.sh          builds v13 (the version this setup was made with)
#         ./build-picom.sh v14      builds another release, e.g. to update later
# Then:   pkill picom, and press Win+Shift+r to start the new one.
set -euo pipefail

VERSION="${1:-v13}"
SRC="$HOME/.local/src/picom"

# Use Ubuntu's own build tools: a newer cmake from conda (or similar) earlier in
# PATH can't build the libconfig that picom downloads ("Compatibility with
# CMake < 3.5 has been removed").
export PATH="/usr/bin:$PATH"

if [ -d "$SRC/.git" ]; then
    git -C "$SRC" fetch --depth 1 origin tag "$VERSION"
    git -C "$SRC" checkout --quiet "$VERSION"
else
    mkdir -p "$(dirname "$SRC")"
    git clone --depth 1 --branch "$VERSION" https://github.com/yshui/picom "$SRC"
fi

cd "$SRC"
if [ -d build ]; then
    meson setup --reconfigure --buildtype=release --prefix="$HOME/.local" -Dwith_docs=false build
else
    meson setup --buildtype=release --prefix="$HOME/.local" -Dwith_docs=false build
fi
ninja -C build
meson install -C build

echo
"$HOME/.local/bin/picom" --version
