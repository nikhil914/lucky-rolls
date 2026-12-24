# Lucky Rolls

Roguelite dice scoring on a 3D felt table. Roll five dice, hold some, reroll the rest, and score a hand. Beat a rising target at each of eight tables. Between tables, spend winnings on charms that bend the scoring rules.

Offline, no ads, no data collection. Android only, portrait. Package `com.redbrickdev.luckyrolls`.

## Download

Version 1.0.0: [lucky-rolls-1.0.0.apk](https://github.com/nikhil914/rolling-towers/releases/download/apps-v1.0.0/lucky-rolls-1.0.0.apk), released from the rolling-towers repository before the game moved here. Version 1.2.0 and later versions are on this repository's [releases page](https://github.com/nikhil914/lucky-rolls/releases).

## Development

Godot 4.6.3 stable, GDScript with static typing, Compatibility renderer, GUT 9.6.1 for tests. Put `godot` on `PATH` or set `GODOT=/path/to/godot`.

```sh
tools/test.sh               # GUT suite plus a 600-frame headless boot; fails on any error or warning
tools/build_apk.sh          # unsigned release APK in build/
tools/build_release.sh      # signed Google Play bundle, see docs/store/README.md
python3 tools/make_store_art.py   # launcher icons, store icon and feature graphic (needs Pillow)
tools/shot.sh out.png 1     # screenshot of level 1 under xvfb
tools/states.sh out/ table looks   # screenshots of set states under xvfb
tools/perf.sh               # draw calls and triangles for three table states
godot --headless --path . -s res://tools/make_data.gd   # regenerate the balance data in data/
```

| Folder | What |
|---|---|
| `rules/` | Game rules as RefCounted and Resource classes, no Nodes, tested headless |
| `view/` | Thin Control views that draw rules state and forward input |
| `data/` | Balance `.tres` files, written by `tools/make_data.gd` |
| `tests/unit/` | GUT tests |
| `kit/` | Shell: title, level grid, settings, results, save, sound, UI helpers |
| `icon/` | Launcher icons |
| `tools/` | Data generator and the test, build and screenshot scripts |
| `addons/gut/` | GUT, excluded from exports |

## Release

1. Bump `config/version` in `project.godot`, and `version/code` in both presets of `export_presets.cfg` to match (1.3.0 is 10300).
2. Add `docs/release-notes/vX.Y.Z.md`.
3. Publish a GitHub release tagged `vX.Y.Z`, or run the **Release** workflow by hand with that tag.

The workflow signs with the repository secrets `RELEASE_KEYSTORE_BASE64`, `RELEASE_KEYSTORE_PASSWORD`, `RELEASE_KEY_ALIAS` and `RELEASE_KEY_PASSWORD`. They hold the Lucky Rolls key made in December 2026. Version 1.0.0 was signed with another key, so uninstall it before installing a later APK. Without the secrets it builds a debug APK instead. A signed release also attaches the Google Play bundle (`.aab`).

## Google Play

The steps, listing text, console answers and graphics are in [docs/store](docs/store/README.md). Privacy policy: https://nikhil914.github.io/lucky-rolls/privacy/

The full handoff report, with the rules as built and the project rules, is in [docs/handoff.md](docs/handoff.md).

## History

Split out of [`apps/lucky_rolls`](https://github.com/nikhil914/rolling-towers/tree/main/apps/lucky_rolls) in nikhil914/rolling-towers on 2026-12-17, with its commit history.

## Third-party licences

| Path | Source | Licence |
|---|---|---|
| `addons/gut` | [GUT 9.6.1](https://github.com/bitwes/Gut) | MIT, see `addons/gut/LICENSE.md` |
| `kit/Fredoka.ttf` | [Fredoka](https://github.com/google/fonts/tree/main/ofl/fredoka) by The Fredoka Project Authors | SIL Open Font License 1.1, see `kit/Fredoka-OFL.txt` |
