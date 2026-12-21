#!/bin/sh
# Build Quran from source and install it to ~/.local (set PREFIX to install elsewhere).
#
#   curl -fsSL https://raw.githubusercontent.com/mikailbayram/quran/master/scripts/install.sh | sh
#   ./scripts/install.sh                 # from a checkout
#
# Pass --uninstall to remove it again (with curl: `... | sh -s -- --uninstall`).
set -eu

REPO=https://github.com/mikailbayram/quran
ID=io.github.mikailbayram.Quran
PREFIX="${PREFIX:-$HOME/.local}"

main() {
    if [ "${1:-}" = "--uninstall" ]; then
        rm -f "$PREFIX/bin/quran" \
            "$PREFIX/share/applications/$ID.desktop" \
            "$PREFIX/share/icons/hicolor/scalable/apps/$ID.svg" \
            "$PREFIX/share/metainfo/$ID.metainfo.xml"
        echo "Removed Quran from $PREFIX (your data in ~/.local/share/quran-desktop is kept)."
        return
    fi

    if ! command -v cargo >/dev/null; then
        echo "Rust is needed to build Quran: install it from https://rustup.rs or your distro's packages." >&2
        exit 1
    fi

    src="$(dirname "$0")/.."
    if [ ! -d "$src/crates/quran-desktop" ]; then
        # Not run from a checkout (piped from curl): fetch the source. The build
        # needs a couple of GB, so keep it out of /tmp, which is often in RAM.
        cache="${XDG_CACHE_HOME:-$HOME/.cache}"
        mkdir -p "$cache"
        src="$(mktemp -d "$cache/quran-build.XXXXXX")"
        trap 'rm -rf "$src"' EXIT
        echo "Downloading the Quran source..."
        curl -fsSL "$REPO/archive/refs/heads/master.tar.gz" | tar -xz -C "$src" --strip-components=1
    fi

    cd "$src"
    cargo build --release --locked
    install -Dm755 target/release/quran "$PREFIX/bin/quran"
    install -Dm644 "data/$ID.desktop" "$PREFIX/share/applications/$ID.desktop"
    install -Dm644 "data/icons/$ID.svg" "$PREFIX/share/icons/hicolor/scalable/apps/$ID.svg"
    install -Dm644 "data/$ID.metainfo.xml" "$PREFIX/share/metainfo/$ID.metainfo.xml"
    echo "Installed Quran to $PREFIX (make sure $PREFIX/bin is on your PATH)."
}

# Run only once the whole script has arrived, so a cut-off download does nothing.
main "$@"
