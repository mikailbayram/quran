#!/bin/sh
# Build and install Quran for the current user (or system-wide with PREFIX=/usr/local and sudo).
#   ./scripts/install.sh              # installs to ~/.local
#   ./scripts/install.sh --uninstall
set -eu

PREFIX="${PREFIX:-$HOME/.local}"
ID=io.github.mikailbayram.Quran
BIN="$PREFIX/bin/quran"
APPS="$PREFIX/share/applications/$ID.desktop"
ICON="$PREFIX/share/icons/hicolor/scalable/apps/$ID.svg"
META="$PREFIX/share/metainfo/$ID.metainfo.xml"
cd "$(dirname "$0")/.."

# Files installed under the app ID used before the rename.
remove_legacy() {
    rm -f "$PREFIX/share/applications/com.quran.Desktop.desktop" \
        "$PREFIX/share/icons/hicolor/scalable/apps/com.quran.Desktop.svg"
}

refresh_caches() {
    command -v update-desktop-database >/dev/null && update-desktop-database "$PREFIX/share/applications" || true
    command -v gtk-update-icon-cache >/dev/null && gtk-update-icon-cache -qtf "$PREFIX/share/icons/hicolor" 2>/dev/null || true
}

if [ "${1:-}" = "--uninstall" ]; then
    rm -f "$BIN" "$APPS" "$ICON" "$META"
    remove_legacy
    refresh_caches
    echo "Removed Quran from $PREFIX (your data in ~/.local/share/quran-desktop is kept)."
    exit 0
fi

cargo build --release
install -Dm755 target/release/quran "$BIN"
install -Dm644 "data/$ID.desktop" "$APPS"
install -Dm644 "data/icons/$ID.svg" "$ICON"
install -Dm644 "data/$ID.metainfo.xml" "$META"
remove_legacy
refresh_caches

echo "Installed $BIN"
case ":$PATH:" in
    *":$PREFIX/bin:"*) ;;
    *) echo "Note: $PREFIX/bin is not on your PATH." ;;
esac
