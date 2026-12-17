# UI REDESIGN: IMPLEMENTATION PROMPT (Lucky Rolls)

Audience: the next session working on Lucky Rolls. Dense spec. Execute in phases (§13).
Adapted from the Last Footstep UI redesign prompt (`docs/ui-redesign-prompt.md` in nikhil914/Game-Last-Footstep): same method (audit, pillars, design system, input, feedback, onboarding, accessibility, sound and haptics, retention, phased delivery), translated from Kotlin/Compose to Godot.
Repo state at time of writing: v1.0.0 (version code 1), one 8-table run, 12 charms.

---

## 0. HARD CONSTRAINTS

- Stack fixed: Godot 4.6.3, GDScript with static typing, Compatibility renderer, portrait 1080x1920, `canvas_items` stretch, `expand` aspect. GUT 9.6.1 tests.
- DO NOT change game rules (`rules/scorer.gd`, `rules/run_state.gd` behaviour), `data/run.tres` or `tools/make_data.gd` tables. `test_scorer.gd` and `test_run_state.gd` stay green unchanged. Add tests; never weaken existing ones.
- New rules-side helpers (save snapshot, score breakdown, daily seed) go in `rules/` as RefCounted with no Node dependencies, and read the existing rules instead of copying them.
- Work only inside `apps/lucky_rolls/`. Change the app's own `kit/` copy, never `apps/_kit/`, `apps/tools/`, `addons/` or the shared release workflow.
- `apps/tools/test.sh lucky_rolls` passes with no ERROR or WARNING before every commit.
- Bump `config/version` (project.godot) and `version/code` (export_presets.cfg) in the PR.
- Placeholder art only: `_draw()` shapes, Labels, StyleBoxFlat. No image assets, no emoji or symbol glyphs the bundled Fredoka font lacks (it has `×`, `·`, `–`, `…`; it lacks arrows, check marks and `★`, so draw those).
- Offline. No ads, IAP, analytics, network, timers or energy. No gambling framing: no chips-and-cards casino look, no slot sounds, no "bet" wording. It is a dice puzzle.
- Every new user-facing string lives in `view/strings.gd`.
- Never use names, art or sounds of existing games. The chips x mult scoring exists in the rules; its presentation must be our own (no blue/red score boxes, no playing-card frames).

## 1. CURRENT STATE AUDIT (v1.0.0)

Files: `main.gd` (extends `Shell`), `kit/shell.gd` (title, settings, game host, results overlay, back), `kit/ui.gd` (theme + widget helpers), `view/lucky_view.gd` (218 lines: HUD, dice row, preview, shop), `view/die_view.gd` (69: drawn die, tap to hold), `rules/*`.

| # | Where | Problem | Fix |
|---|---|---|---|
| A1 | run | Killing the app loses the run. Back button drops the run with no warning | Save a snapshot after every action; Continue on title (§8) |
| A2 | game top bar | Text "Back" button 220 px wide; title repeats the app name | Icon back + help buttons, title "Table n of 8" (§5.1) |
| A3 | HUD | "Hands 4 Rerolls 2 Coins 4" as one muted line; hands left is the most important number | Counters with shapes: hand pips, reroll badge, coin chip (§5.1) |
| A4 | HUD | 8 tables shown only as "Table 1/8" | Table track: 8 nodes, cleared / current / ahead (§5.1) |
| A5 | charms | `title: text` chips at 26 px, wrap off, overflow on 5 charms | Charm tiles: 5 slots, short effect + name, tap for full text (§5.3) |
| A6 | dice | Scoring dice only differ by pip colour (red vs ink); colour-only cue | Scoring = raised + gold underline bar; held = lift + "HELD" tab + outline (§5.2) |
| A7 | dice | Shake jitter only; faces jump to result | Tumble: faces cycle then settle, staggered (§7) |
| A8 | preview | "Three of a kind  45 x 3 = 135" with no link to the target | Readout: hand name, chips x mult, "= total", and "n more to clear" or "Clears the table" (§5.4) |
| A9 | score | Total lands instantly; charms never show they fired | Count-up: base, each scoring die, each charm that changed the result, then total (§7) |
| A10 | onboarding | One permanent grey line "Tap dice to hold them" | Three coach steps on first run, Help sheet always reachable (§9) |
| A11 | rules knowledge | Nine hands, their values and the star face are never explained | Help sheet with hand table drawn with mini dice, charms list, star face card (§9.2) |
| A12 | shop | Long list of panels, "Buy 4" with no coin cue, star face unexplained, no scroll | Wallet chip, offer cards with tile + price, owned slots, scroll, clear primary "Next table" (§6) |
| A13 | results | "Out of luck" + plain text incl. seed; stars 3 or 0 | Result sheet: table track, best hand, charms used, seed as small caption (§8.3) |
| A14 | accessibility | Dice are not focusable, have no names; no keyboard play; no live announcements | Dice as Buttons with `accessibility_name`; keys 1-5, R, S, H; live readout (§10) |
| A15 | motion | No reduce-motion option | Setting; all tweens collapse to instant (§10) |
| A16 | sound | Six fixed tones; no pitch, same "tap" for hold and buttons | Hold/release, tumble ticks, rising pentatonic per scoring step, clear jingle (§11) |

## 2. DESIGN PILLARS

1. The table is the hero. Dice sit on a felt table panel in the middle of the screen; everything else frames it.
2. Every press answers within one frame (visual) and with sound and haptic at once. Many small responses to one action, never one big one.
3. The number that matters is always visible: how far the table score is from the target, how many hands are left.
4. Show the maths. The player learns the scoring by watching it count, not by reading it.
5. Calm between actions: no idle motion on the dice, no flashing.
6. Progress is always saved. Leaving never loses a run.

## 3. VISUAL DESIGN SYSTEM (`view/look.gd`, `kit/ui.gd`)

### 3.1 Tokens
- Spacing: 8, 16, 24, 40, 64 px (viewport px; 3 px ~ 1 dp on a 360 dp phone). Radii: 16 chips, 28 cards, 40 sheets, pill buttons.
- Type (Fredoka, bundled OFL): Display 110, Title 72, Heading 56, Body 46, Label 40, Caption 36. Nothing under 36 px (12 sp).
- Hit targets at least 132 px tall (44 dp); dice at least 170 px wide.
- Motion: fast 0.12 s, base 0.22 s, slow 0.4 s; enter ease-out cubic, exit ease-in; spring via `Tween.TRANS_BACK`.

### 3.2 Colour
- Base UI keeps the kit's ink navy `BG`, `PANEL`, `TEXT`, `MUTED`.
- Table felt `#1d3a37`, felt edge `#14292a`, felt line `#2b5550`.
- Die ivory `#f4f1ea`, pip ink `#2b2d3a`, scoring underline gold.
- Score roles, each paired with a shape so colour is never alone: chips gold (coin disc), mult accent violet `#b07cf0` (cross), times-mult coral `#ff8a65` (double cross), rerolls teal `#4fd1c5` (loop).
- All text 4.5:1 or better on its background; a unit test checks the token pairs.

## 4. TABLE LAYOUT (game screen, portrait, top to bottom)

1. Top bar 132 px: [back icon] [title "Table 3 of 8"] [help icon].
2. Table track: 8 nodes joined by a line. Cleared = filled disc with a drawn tick, current = ring + accent fill, ahead = hollow. Under it the target in words.
3. Score meter: pill bar, table score over target, gold fill, target notch at the end; animates on score.
4. Counters row: Hands (n pips, used ones hollow), Rerolls (number + loop icon), Coins (number + coin disc).
5. Charm slots: 5 tiles (max_charms), empty slots as dashed outlines.
6. Felt table: 5 dice centred, hold tabs under held dice, scoring underline under scoring dice.
7. Readout: hand name (Title), `chips × mult = total` (Heading, gold / violet / white), status line ("85 more to clear" / "Clears the table" / "Last hand").
8. Action bar: [Reroll + badge n] [Score hand] (primary), 132 px, full width split.

## 5. COMPONENTS

### 5.1 HUD
- Title in the shell top bar comes from the view ("Table n of 8", "Charm shop").
- Hands pips: `hands_per_table` discs, left ones filled.

### 5.2 Die (`view/die_view.gd`)
- Extends `Button` (flat, empty styleboxes) so it gets focus, keyboard activation and a screen reader role for free; draws itself in `_draw()`.
- States: normal, held (lift 12 %, violet outline, "HELD" tab under it), scoring (gold bar under it, pips stay ink), tumbling (faces cycle every 0.05 s), focused (2-px white ring).
- Star face: drawn gold star; accessibility name says "star, counts as any number".

### 5.3 Charm tile (`view/charm_tile.gd`)
- 1/5 of the width, square-ish. Top: role band (gold chips / violet mult / coral times / teal reroll) with a drawn role icon. Middle: short effect ("+4 mult", "×1.5"). Bottom: name (Caption).
- Tap: shows full text in the readout status line for 2.5 s. Pulse (scale 1.12, base) when it changes a score.

### 5.4 Readout
- When the dice show no hand above High die the status suggests holding.
- Tap the readout opens the Help sheet on the hands page.

## 6. SHOP

- Header: "Table n cleared" + "+c coins" earned this table. Wallet chip on the right.
- Offers: cards with the charm tile at left, name + full text, price button "Buy · 4" with coin disc. Disabled reason in the button text ("Too few coins", "Slots full").
- Your charms: the 5 slots; tap one to select, then "Sell for n".
- Extras row: "New charms · 2", "Star face · 6" with a one-line explanation of the star face under it.
- Primary full-width button: "Next table · target 140". The content scrolls; the primary button never does.

## 7. FEEDBACK AND MOTION

| Event | Visual | Sound | Haptic |
|---|---|---|---|
| Hold / release | die lifts / drops 0.12 s, tab slides | hold: short up tick; release: down tick | 10 ms |
| Reroll | free dice tumble 0.3 s, staggered 0.04 s per die, land with a small squash | tick per settle | 20 ms on press |
| Score | readout locks; base chips; each scoring die bumps (+pips floats up) 0.11 s; each charm that changed chips or mult pulses 0.16 s; total pops; meter fills 0.4 s | pentatonic step per die and charm (C D E G A, rising); total chord | 8 ms per step, 40 ms on total |
| Table cleared | banner "Table cleared" over the felt, coins count up | coin + rise | 60 ms |
| Run over / won | result sheet | lose / win | 60 ms |
| Invalid (reroll with all held or none left) | button shake 3 cycles 0.18 s | low bonk | 30 ms |

- Score sequence total under 1.6 s; any tap during it skips to the end.
- Visual randomness (tumble faces) uses its own RNG, never `RunState.rng`, so seeded runs replay.

## 8. FLOW AND PERSISTENCE

### 8.1 Title
- Two drawn dice above the name. Buttons: Continue run (primary, only when a run is saved, shows "Table n of 8"), New run, Daily run, How to play, Settings. Best line under the name.
- New run while a run is saved asks first.

### 8.2 Save
- `rules/run_snapshot.gd`: `to_dict(run)` and `from_dict(def, d)`; stores seed, rng state, phase, table, scores, hands, rerolls, coins, charms and offers by id, faces, held, die faces, best hand, last result. A restored run continues with exactly the rolls the original would make (test).
- Saved under `Save["run"]` after every action; removed when the run ends.

### 8.3 Results
- Head "Run won!" or "Run over at table n". Table track, best hand, charms held, seed as caption. Buttons: New run (primary), Menu.

## 9. ONBOARDING AND HELP

### 9.1 Coach (first run only, `Save["tips"]`)
1. "Tap a die to hold it." until the first hold.
2. "Reroll changes the dice you did not hold." until the first reroll or score.
3. "Score the hand. Beat the target within 4 hands." until the first score.
Shown as a bubble above the felt; the target control pulses once (not with reduce motion). Settings has "Show tips again".

### 9.2 Help sheet
- Hands: all 9 from `def.hands`, each row with an example drawn with mini dice, chips and mult.
- Scoring formula in one line, star face card, all 12 charms with their short effect, controls (tap, keys).

## 10. ACCESSIBILITY

- Dice, charm tiles and icon buttons have `accessibility_name`; the readout is a live region (`accessibility_live` polite) announcing the hand and score.
- Keyboard: 1 to 5 hold, R reroll, S score, H help, Esc back. Focus ring on dice.
- Colour never alone (§3.2, §5.2). Contrast test.
- Reduce motion setting: tumble, count-up, pulses and banners become instant; nothing flashes faster than 3 per second.
- Text never under 36 px; labels wrap rather than clip.

## 11. SOUND AND HAPTICS

- `kit/sfx.gd` gains `play(name, pitch)` (uses `AudioStreamPlayer.pitch_scale`) and tones: hold, release, tick, step, chord, bonk.
- Pentatonic ratios for steps: 1, 9/8, 5/4, 3/2, 5/3, 2, 9/4 ... capped at 4.
- Haptics through `Sfx.buzz(ms)`, respecting the Vibration setting.

## 12. RETENTION (ethical)

- Daily run: seed from the local date (`rules/daily.gd`), same run for everyone on that day. Best table and best hand per day saved; title shows today's best.
- Personal bests on the title. No streak pressure, no notifications.

## 13. PHASED DELIVERY (one PR for Lucky Rolls; one commit per phase)

| Phase | Scope | Acceptance |
|---|---|---|
| P1 Foundation | tokens, strings, kit hooks (title actions, top bar actions, results body, settings extras), run snapshot + Continue, reduce-motion setting | snapshot round trip and replay tests; Continue resumes the same dice |
| P2 Table | felt panel, die redesign, table track, meter, counters, charm tiles, readout | screenshots at 540x960 of roll, held, shop |
| P3 Input | dice as Buttons, keyboard, tap-to-skip, invalid feedback | keyboard-only run reaches the shop |
| P4 Feel | tumble, score count-up with breakdown, charm pulses, banners, sfx pitch, haptics | breakdown test (steps sum to `Scorer.score`); reduce motion makes it instant |
| P5 Onboarding + a11y | coach steps, Help sheet, accessibility names, live readout | coach shows once; names present (test) |
| P6 Retention | daily run, bests, results sheet | daily seed deterministic per date (test) |

Per PR: screenshots under `docs/screenshots/` linked from the PR (plain links), the list of what to check on a phone, version bump.

## 14. OPEN QUESTIONS

1. Playtest the count-up length; 1.6 s may feel long by table 8 with 5 charms. Tap-to-skip covers it for now.
2. Ascension and more charms (handoff open ideas) need rules work; out of scope here.
3. Store screenshots and a privacy policy page before Play.
