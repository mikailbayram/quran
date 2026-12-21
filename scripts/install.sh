#!/bin/sh
# Build Quran and install it to ~/.local (set PREFIX to install elsewhere).
#   ./scripts/install.sh
#   ./scripts/install.sh --uninstall
set -eu
cd "$(dirname "$0")/.."

PREFIX="${PREFIX:-$HOME/.local}"
ID=io.github.mikailbayram.Quran

if [ "${1:-}" = "--uninstall" ]; then
    rm -f "$PREFIX/bin/quran" \
        "$PREFIX/share/applications/$ID.desktop" \
        "$PREFIX/share/icons/hicolor/scalable/apps/$ID.svg" \
        "$PREFIX/share/metainfo/$ID.metainfo.xml"
    echo "Removed Quran from $PREFIX (your data in ~/.local/share/quran-desktop is kept)."
    exit 0
fi

cargo build --release
install -Dm755 target/release/quran "$PREFIX/bin/quran"
install -Dm644 "data/$ID.desktop" "$PREFIX/share/applications/$ID.desktop"
install -Dm644 "data/icons/$ID.svg" "$PREFIX/share/icons/hicolor/scalable/apps/$ID.svg"
install -Dm644 "data/$ID.metainfo.xml" "$PREFIX/share/metainfo/$ID.metainfo.xml"
echo "Installed Quran to $PREFIX (make sure $PREFIX/bin is on your PATH)."
