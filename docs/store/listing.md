# Store listing text

Paste these into Play Console > Grow users > Store presence > Main store listing.

## App name (max 30)

Lucky Rolls: Dice Roguelite

(27 characters. The launcher label on the phone stays "Lucky Rolls". The longer name sets it apart from "Lucky Rollers", another dice game already in the stores.)

## Short description (max 80)

Roll five dice, hold the best, and bend the scoring with charms. Offline, no ads

## Full description (max 4000)

Roll five dice. Hold the ones you like, reroll the rest, and score the hand. Beat the target before your hands run out, then pick a charm that changes how the next table scores.

Lucky Rolls is a short roguelite about dice and arithmetic. A run is eight tables, each with a higher target than the last. Good rolls help, but the charms you choose decide how far you get.

HOW IT PLAYS
- Tap dice to hold them and reroll the others. You get two rerolls a hand and four hands a table.
- Nine hands score, from a high die up to five of a kind.
- Your score is chips times mult. The game shows the total before you commit.
- Beat the target to earn coins for the charm shop.

CHARMS THAT BEND THE RULES
- Twelve charms: more mult on pairs, extra chips for every six, an extra reroll, triple mult on four of a kind and more.
- Hold up to five at once and look for the ones that work together.
- Add a star face to a die. A star counts as any number.

SOMETHING NEW EACH DAY
- A daily run with the same dice for everyone.
- A streak that forgives: freezes cover the odd missed day.
- Three small goals a day, with one free swap.
- 18 awards, and dice, felt and rail styles you unlock by playing.

PLAY YOUR WAY
- No ads and no in-app purchases. Coins are earned in a run and spent in that run.
- Works offline. No account needed.
- Stop any time and carry on from the same table later.
- Settings for sound, vibration, reduced motion, screen shake and graphics detail, with a simple flat board for older phones.

There is no betting in Lucky Rolls and nothing to win or lose outside the game.

## Category and tags

- App or game: Game
- Category: Strategy. Do not pick Casino: that category is for gambling-style games and this has no betting.
- Tags (up to 5, picked from the list in the console): Strategy, Roguelike, Dice, if they are offered. Skip any casino or gambling tag.

## Contact details

- Email: your developer contact email (required, shown publicly)
- Website: leave empty while this repository is private
- Privacy policy URL: https://nikhil914.github.io/lucky-rolls/privacy/

## Graphics (in graphics/)

| Asset | File | Play spec |
| --- | --- | --- |
| App icon | icon-512.png | 512 x 512, 32-bit PNG |
| Feature graphic | feature-graphic.png | 1024 x 500, no alpha |
| Phone screenshots | screenshot-1 to 6 | 1080 x 1920, 9:16, 24-bit PNG without alpha (2 to 8 needed) |

Keep screenshot 1, a hand being held at the table, first. The screenshots come from the `store_` states:

```sh
RES=1080x1920 tools/states.sh /tmp/shots store_held store_cleared store_shop store_daily store_looks store_title
```

They are saved with an alpha channel, which Play does not accept, so convert them to RGB before copying them here. Then run `python3 tools/make_store_art.py` to redraw the icons and the feature graphic.
