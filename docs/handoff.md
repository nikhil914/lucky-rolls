# Lucky Rolls: handoff

Everything needed to pick up Lucky Rolls as its own project, without reading the rest of the repository first.

## At a glance

| | |
|---|---|
| Game | Lucky Rolls |
| Type | Standalone Android app, portrait |
| Package | `com.redbrickdev.luckyrolls` |
| Version | 1.4.0 (version code 10400) |
| Engine | Godot 4.6.3 stable, GDScript, Compatibility renderer |
| Tests | GUT 9.6.1, kept in `addons/gut` |
| Code | [nikhil914/lucky-rolls](https://github.com/nikhil914/lucky-rolls), split out of [`apps/lucky_rolls/`](https://github.com/nikhil914/rolling-towers/tree/main/apps/lucky_rolls) in [nikhil914/rolling-towers](https://github.com/nikhil914/rolling-towers) with its history |
| Latest release | [apps-v1.0.0](https://github.com/nikhil914/rolling-towers/releases/tag/apps-v1.0.0), APK: [lucky-rolls-1.0.0.apk](https://github.com/nikhil914/rolling-towers/releases/download/apps-v1.0.0/lucky-rolls-1.0.0.apk) |
| All releases | New releases: https://github.com/nikhil914/lucky-rolls/releases. Version 1.0.0 stays on https://github.com/nikhil914/rolling-towers/releases |
| Status | Released 2026-12-12 as a signed sideload APK. Not on Play yet; the release kit is in [store/](store/README.md). |

## What the game is

Roguelite dice scoring. Roll five dice, hold some, reroll the rest, and score a hand. Beat a rising target at each of eight tables. Between tables, spend winnings on charms that bend the scoring rules.

### Rules as built

- A run is 8 tables with targets from the run data. Per table: 4 hands, 2 rerolls per hand. Tap dice to hold.
- Hands: high die, pair, two pair, three of a kind, small straight, full house, large straight, four of a kind, five of a kind, each with base chips and mult.
- Score = (base chips + pips of scoring dice + charm chips) x (base mult + charm mult) x charm multipliers.
- Beat the target: coins (base + 1 per unused hand). Miss after the last hand: run over.
- Shop between tables: three seeded charms, reroll for 2 coins, hold up to 5, sell for half.
- Twelve charms, for example Pair Pals (+4 mult on a pair or better), Sixth Sense (each scoring 6 gives +12 chips), Ladder (x1.5 on straights), Spare Hand (+1 reroll).
- Twist: Loaded die in the shop turns one face into a star face that counts as any value.
- Seeded run; the seed shows on the results screen.
- Daily run: one seed per local date. The first finish of the day is the scored one; later runs and the last 7 dailies are practice.

### Around the runs (1.2.0)

- Forgiving daily streak (`rules/streak.gd`): finishing the daily, won or lost, counts the day. Two freezes at most cover missed days on their own; one comes back every 7 days played. Best streak and days played never reset.
- Daily goals (`rules/daily_goals.gd`): three a day from a pool of 13, picked from the date, one free swap. All three done gives one look point.
- Looks (`rules/looks.gd`): 10 earnable table styles (dice, pips, felt, rail), each unlocked by a stated play count, never bought or random.
- Awards (`rules/achievements.gd`): 18 awards with up to three tiers, read from stats counters.
- Stats (`rules/stats.gd`): counters, best score per table, the last 20 runs with seeds, and the charm book.
- `rules/progress.gd` ties these together; the table reports events and shows earned notes as a toast.

### The 3D table (1.2.0)

- Screen margins come from `Ui.safe_margins()`, which reads the display safe area on phones and always keeps 24 dp clear at the bottom for swipes. Play and shop buttons use `Ui.raise_button()` (48 dp, raised edge).
- With reduce motion the score, the lit charms and the cleared banner show at once and stay for `LuckyView.READ_TIME`. Any new cue needs a still version too.
- `view/shape_batch.gd` draws rows of discs and lines in one call. Prefer it to many `draw_circle` calls, each of which is a draw call.
- `view/dice_stage.gd` is what the table needs from a dice drawer. `view/dice_stage_3d.gd` draws the 3D table in a SubViewport (orthographic camera at 57°, one warm lamp without shadow maps, blob shadows, felt, a rail with a seat per held die, charm shelf). Dice shade by world height and facing in the shader, never in the mesh, because a shade baked into a die turns with it. Dust, sparks, shadows and rings come from fixed MultiMesh pools; `LEVELS` says how much of each a quality level uses. `view/dice_stage_2d.gd` keeps the 1.1.0 flat dice, used by **Graphics: Simple board**.
- Dice only animate toward the faces the rules rolled: the tumble ends on `MeshKit.face_up(slot)` for the rolled face.
- `view/mesh_kit.gd` builds every mesh in code (rounded boxes, dice with recessed pips and raised stars, charm tokens), cached and shared.
- `view/effects_clock.gd` gives hit stop without touching `Engine.time_scale`; `view/shake.gd` is trauma shake; `kit/sfx.gd` has named haptic patterns.
- `view/quality_watch.gd` steps Auto down (High, Balanced, Saver) when P90 frame time stays over 20 ms for 3 s, and offers the simple board once if Saver stays over 33 ms. Menus run at 30 fps, play at 60.

### Content

One 8-table run, 12 charms. All in `data/run.tres` (RunDef with HandDef and CharmDef sub-resources).

Full design brief: [docs/new-games/build-prompt.md](https://github.com/nikhil914/rolling-towers/blob/main/docs/new-games/build-prompt.md) (section "Game 4"). Market reasoning: [docs/new-games/trend-research.md](https://github.com/nikhil914/rolling-towers/blob/main/docs/new-games/trend-research.md).

## Where everything is

All paths are relative to the repository root.

| Path | What |
|---|---|
| `project.godot` | Project settings: 1080x1920 portrait, `canvas_items` stretch, `expand` aspect, autoloads `Save` and `Sfx` |
| `export_presets.cfg` | Two presets: **Android** (sideload APK) and **Android Play** (AAB). Package `com.redbrickdev.luckyrolls`, arm64-v8a and armeabi-v7a, app data backup off. Exports exclude `tests/*`, `tools/*`, `addons/*` |
| `main.tscn`, `main.gd` | Entry scene. `main.gd` extends `Shell` (`kit/shell.gd`) and plugs in the title, levels and game view |
| `rules/` | Game rules, no Node dependencies: `charm_def.gd` (CharmDef), `hand_def.gd` (HandDef), `run_def.gd` (RunDef), `run_state.gd` (RunState), `scorer.gd` (Scorer) |
| `view/` | Thin views that draw rules state and forward input: `lucky_view.gd`, the dice stages, `mesh_kit.gd`, `title_die.gd` |
| `data/` | Balance: `run.tres` (RunDef, written by `tools/make_data.gd`) |
| `tools/` | `make_data.gd` regenerates the balance data. Run with `godot --headless --path . -s res://tools/make_data.gd`. The tuning tables live at the top of that script. `test.sh`, `build_apk.sh` and `shot.sh` (+ `shot.gd`) run the tests, export the APK and take screenshots |
| `tests/unit/` | GUT tests (97): rules, streak, goals, stats, awards and looks, progress and save migration, feel and quality, the 3D stage, safe area and touch sizes |
| `kit/` | Shell shared with the other small games, first copied from [`apps/_kit/`](https://github.com/nikhil914/rolling-towers/tree/main/apps/_kit) in rolling-towers and now kept here: `save.gd` (JSON save in `user://save.json`), `sfx.gd` (synthesised tones and haptics), `shell.gd` (title, level grid, settings, results, Android back), `ui.gd`, `star_row.gd`, Fredoka font and its OFL licence |
| `icon/` | `icon_192.png`, adaptive `foreground.png`, `background.png` and `monochrome.png` (432x432), made by `tools/make_store_art.py` from `art/icon/die_star.png` |
| `art/` | Painted pictures, loaded through `view/art.gd`: `charms/` (256x256, one per charm id), `awards/` (128x128 medals), `icon/` (1024x1024 launcher icon master, not exported) |

Also in this repository:

| Path | What |
|---|---|
| `addons/gut/` | GUT 9.6.1 test framework (MIT, see `addons/gut/LICENSE.md`). Exports skip it |
| `.github/workflows/release.yml` | Builds, signs and publishes the APK for a `v*` release tag |
| `docs/release-notes/` | Notes for each release tag, used as the release body |

## Build, test, release

From the repository root, with `godot` 4.6.3 on `PATH` (or `GODOT=/path/to/godot`):

```sh
tools/test.sh                # GUT suite + 600-frame headless boot, fails on any ERROR or WARNING
tools/build_apk.sh           # unsigned release APK at build/lucky_rolls-unsigned.apk
tools/build_apk.sh debug     # debug export (needs GODOT_ANDROID_KEYSTORE_DEBUG_* set)
tools/shot.sh out.png 1      # screenshot of level 1 under xvfb; taps are window coords (540x960)
tools/states.sh out/ table held results looks   # screenshots of set states (RES=1080x1920 for full size)
tools/perf.sh                # draw calls and triangles for three table states (GFX=saver etc.)
```

### Settings and save keys added in 1.2.0

| Key | What | Default |
|---|---|---|
| `graphics` | auto, high, balanced, saver, simple | auto |
| `auto_level` | where Auto settled last time | high |
| `shake` | off, low, full | full |
| `simple_offer` | the simple board offer: asked, yes, no | not set |
| `looks` | equipped look per slot | the starters |
| `stats`, `streak`, `goals` | see Around the runs | empty |
| `first_run_done`, `last_open` | first-run flow and the welcome back line | not set |
| `perf_overlay` | debug builds: fps, draws and triangles (tap the version in Settings five times) | off |

The `daily` key now keeps scored results for 60 days instead of one. A 1.1 save loads unchanged and its best table and best hand seed the new stats.

`build_apk.sh` needs the Godot 4.6.3 Android export templates and `ANDROID_HOME` pointing at an SDK with build-tools (only `zipalign` and `apksigner` are used, for signing afterwards).

Release (signed APK on GitHub):

1. Bump `config/version` in `project.godot`, and `version/code` in both presets of `export_presets.cfg` to match (1.4.0 is 10400; `tools/build_release.sh` sets it).
2. Add notes at `docs/release-notes/vX.Y.Z.md`.
3. Publish a GitHub release with tag `vX.Y.Z`, or run the **Release** workflow by hand with that tag ([Actions](https://github.com/nikhil914/lucky-rolls/actions/workflows/release.yml)). `build: release` signs with the repository secrets `RELEASE_KEYSTORE_BASE64`, `RELEASE_KEYSTORE_PASSWORD`, `RELEASE_KEY_ALIAS`, `RELEASE_KEY_PASSWORD`; `build: debug` makes `com.redbrickdev.luckyrolls.debug` that installs next to the release app.
4. Without the four secrets in this repository, a `release` build falls back to a debug APK.
5. A `release` build also makes the Google Play bundle from the **Android Play** preset (Gradle, AAB, target SDK 36) with `tools/build_release.sh` and attaches it. See [store/README.md](store/README.md).

Keep the package name and the signing key. Android only installs an update over an app signed with the same key, and Play never allows a package name change.

## Project rules carried over

- Rules in `RefCounted` or `Resource` classes, no Nodes, testable headless. Views stay thin.
- All tuning numbers in `.tres`; regenerate with the `tools/` script rather than hand-editing.
- Seeded `RandomNumberGenerator` and fixed steps, so a level or run replays from its seed.
- Touch first: hit targets at least 48 dp (about 120 px at 1080 wide); mouse emulation on for desktop.
- Charm pictures, award medals and the launcher icon are painted PNGs in `art/`. The table, dice, looks and button icons are drawn in code. UI from Containers.
- Offline. No ads, analytics, network or plugins without asking the owner.
- Never use names, art, levels or audio of existing games.
- Git author `Nik <nikhilranjan914@gmail.com>`, Conventional Commit messages, no tool or assistant attribution anywhere.
- Never create, read or commit keystores or passwords.

## Open ideas

- Ascension levels (harder targets) after a win.
- Daily seeded run with a shared seed.
- More charms and die upgrades.

## Starter brief for a new project

Paste this as the first message or the project instructions of a new project for this game:

> You are working on **Lucky Rolls**, a small offline Android game in Godot 4.6.3 (GDScript, static typing, Compatibility renderer, portrait 1080x1920), package `com.redbrickdev.luckyrolls`, current version 1.4.0. The code is at https://github.com/nikhil914/lucky-rolls. Read `docs/handoff.md` first. Rules live in `rules/` with no Node dependencies, views in `view/`, balance in `data/*.tres`, GUT tests in `tests/unit/`. Run `tools/test.sh` before every commit; it must pass with no errors or warnings. Follow the project rules in that file.
