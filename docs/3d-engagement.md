# 3D look and daily play (1.2.0)

Plan and audit for moving the Lucky Rolls table to 3D and giving players a fair reason to come back the next day. The game rules, balance data and seeds do not change.

## Audit of 1.1.0

| Where | Today | Change |
|---|---|---|
| Title (`main.gd`, `kit/shell.gd`) | Three drawn dice, New run, Daily run, How to play, Settings. Best table and today's daily on the title. | Small 3D die rolls in a loop and lands on a star. Order: Continue, Daily (with streak), today's goals, New run. Collection, Stats and Achievements open from the title after the first finished run. First launch skips the title and deals the first table. |
| Table (`view/lucky_view.gd`) | Felt panel with five 2D dice (`view/die_view.gd`), held dice lift and get a HELD tab, scoring dice get a gold bar. Coach bubble for the first three actions. | The felt becomes a 3D table seen from above at 52°: five chunky dice with recessed pips, a wooden rail at the front where held dice rest, a charm shelf at the back. The 2D dice stay behind **Graphics: Simple board**. |
| Roll | Free dice flicker through random faces for 0.3 s, then land with a squash. | Free dice tumble across the felt with 3 to 5 bounces and land exactly on the faces the rules rolled. |
| Scoring (`_animate_score`) | Each scoring die bumps with +chips, charms pulse, chips × mult counts up, a chord on the total. | Scoring dice hop in turn with a +chips label and rising pitch, charm tokens on the shelf glow, the total counts up. Beating the target gives a short hit stop and a chip shower; four and five of a kind get a short camera push. Tap still skips. |
| Charms (`view/charm_tile.gd`) | 2D tiles with role band, short effect and name. | The tiles stay (they carry the text); a matching 3D token per charm sits on the shelf and glows when it fires. |
| Shop | 2D list of offers, owned charms, extras. | Unchanged layout. Seen charms are recorded in the charm book. |
| Results (`main.gd` `result_body`) | Head, table track, tables cleared, best hand, new best, charms, seed, New run, Menu. | Adds per-category new bests, progress toward the next look, Copy result on dailies, and what was unlocked. Still New run and Menu, no auto start. |
| Daily (`rules/daily.gd`) | Same seed for everyone per local date. Replays keep the best. | First finished daily of the day is the scored one; later runs are practice and never change it. The last 7 dailies are playable as practice. Finishing the daily (win or lose) counts for a forgiving streak. |
| Settings | Sound, Vibration, Reduce motion, Show tips again, How to play. | Adds Graphics (Auto, High, Balanced, Saver, Simple board) and Shake (Off, Low, Full). Debug builds get a frame overlay. |
| Sound and haptics (`kit/sfx.gd`) | Synthesised tones, one buzz length. | Named haptic patterns (tick, select, thud, success, error), a felt knock when dice land, ±3% pitch on repeats. |
| Save (`kit/save.gd`) | `best_table`, `best_hand`, `daily`, `run`, `tip_step`, settings. | New keys with defaults: `streak`, `goals`, `stats`, `looks`, `history`, `graphics`, `auto_level`, `shake`, `first_run_done`, `simple_offer`. A 1.1.x save loads unchanged. |

## Plan

1. Stage split: `view/dice_stage.gd` (what the table needs from any drawer), `view/dice_stage_2d.gd` (the 1.1.0 dice, no visual change).
2. 3D table: `view/mesh_kit.gd` (rounded box, chamfer cylinder, blob shadow, dice with pips), `view/dice_stage_3d.gd` (SubViewport, orthographic camera at 52°, one warm sun, blob shadows, felt, rail, charm shelf).
3. Feel: `view/effects_clock.gd` (hit stop and slow motion without `Engine.time_scale`), `view/shake.gd` (trauma shake), named haptics, pooled chip shower, idle charm bob.
4. Engagement: `rules/streak.gd`, `rules/daily_goals.gd`, `rules/looks.gd` (collection), `rules/achievements.gd`, `rules/stats.gd` (personal bests, run history, charm book), sheets for each.
5. Performance: `view/quality_watch.gd`, quality levels, `tools/perf.gd`, debug overlay, 30 fps on menus.
6. Finish: screenshots in `docs/screens/3d/`, release notes, handoff.

## Budget for this game

50 mesh nodes on the table screen, 8 materials, 64 live particles, 90 draw calls, 60k triangles.
