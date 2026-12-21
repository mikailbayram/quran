# Contributing

Bug reports, fixes and features are all welcome. For anything larger than a small
fix, open an issue first so we can agree on the approach before you write it.

## Building

You need GTK ≥ 4.22, libadwaita ≥ 1.9, GStreamer and a recent stable Rust toolchain
(see the [README](README.md#install) for package names).

```sh
cargo run -p quran-desktop            # home screen
cargo run -p quran-desktop -- 2:255   # open a verse
```

## Before opening a pull request

CI runs these three and fails on any warning:

```sh
cargo fmt --all --check
cargo clippy --workspace --all-targets -- -D warnings
cargo test --workspace
```

Keep each pull request to one change, and include a screenshot for anything
visible. If you touch the Mushaf layout, check a few awkward pages as well as an
ordinary one: 1–2 (centred, short lines), 187 (surah start without Bismillah) and
604 (several surahs on one page).

## Where things live

- `crates/quran-core` — API client, SQLite cache, models and settings. No GTK;
  anything a future mobile or CLI front end would share belongs here, with tests.
- `crates/quran-desktop` — the GTK4/libadwaita app. `src/ui/` holds one module per
  screen or widget; `src/ctx.rs` is the shared application state.

The debugging hooks in the README's Development section (`QURAN_DEBUG_DIR`,
`QURAN_PROFILE`, `QURAN_LAYOUT_DEBUG`) let you drive and time the app without
clicking through it.

## Quran text

The text, translations and timings come from the quran.com API and are shown
unmodified. Never edit, normalise or "correct" Quran text in code. If something
displays wrongly, the fix is in rendering or in the upstream data, and it should be
reported with the verse key.

## License

By contributing you agree that your work is released under the [MIT License](LICENSE).
