# App content answers

Answers for Play Console > Policy > App content. Each answer lists its basis in the game. Re-check them if the game ever adds ads, analytics, accounts, purchases or online features. Sources for the rules are in [README.md](README.md#play-rules-checked).

## Privacy policy

https://nikhil914.github.io/lucky-rolls/privacy/

It is also in the game: Settings > Privacy and credits, as text and as a link.

## Ads

No, my app does not contain ads.

## App access

All functionality is available without special access (no login). The daily run, goals and looks open after the first finished run, which is not an access restriction.

## Content rating (IARC questionnaire)

- Email for the rating certificate: your contact email
- Category: Game
- Violence, fear, sexuality, language, controlled substances: No
- Gambling with real money, or prizes with real value: No
- Users can interact or exchange content: No
- Shares user location: No
- Allows purchases of digital goods: No
- Web browser or search engine: No

**The simulated gambling question needs care.** Read the exact wording in the console before answering.

- What the game has: five dice, hands named like poker hands (pair, full house), a felt table, "chips" and "mult" as score terms, and coins spent on charms.
- What it does not have: a stake, a wager, odds, a payout, a casino, or coins that can be bought or cashed out. A run starts with 4 coins; more come from beating tables and selling charms, and they end with the run.
- If the question is about betting or wagering, or games normally played in a casino for stakes: the honest answer is **No**.
- If the question also covers gambling themes or imagery without betting: answer **Yes** for that part. The likely result is around PEGI 12 or ESRB Teen, which still fits the 13+ audience below.

Google has treated games of this kind as gambling before: [Luck be a Landlord](https://kotaku.com/balatro-luck-landlord-google-play-store-gambling-mobile-1851731303) was told it "contains gambling" and had to change its answers. If Google disagrees with a No, redo the questionnaire with Yes. Do not risk a removal for a misrepresented rating over one descriptor.

Basis: `rules/run_state.gd` (coins and shop) and `rules/scorer.gd` (scoring).

## Target audience and content

- Target age groups: 13-15, 16-17, 18 and over.
- If asked whether the store listing could unintentionally appeal to children: **No**. The listing shows a wooden dice table and painted objects such as a ladder and a clover, with no characters, animals or cartoon animation. Google gives young characters and youthful animation in the graphics as [reasons to reject a listing](https://support.google.com/googleplay/android-developer/answer/9867159).
- In the game, two of the twelve charm pictures (Pair Pals and Crowd) are small wooden dolls. They are kept out of the store graphics on purpose. If Google objects to them anyway, change those two pictures and keep the 13+ age groups.

Leave the under-13 groups out: a dice game with casino-like imagery does not belong in the Families programme.

## Data safety

- Does your app collect or share any of the required user data types? **No**
- Encryption in transit and deletion requests: not applicable, nothing is sent.

The form is required even when nothing is collected, and data that stays on the device does not count as collected.

Basis: the exported app asks only for vibration (no internet permission), Android backup is off, and there is no analytics, ads or crash reporting SDK. Progress is saved in `user://save.json` on the device. Copy result puts text on the clipboard only when the player taps it.

## Other declarations

| Section | Answer |
| --- | --- |
| Government apps | No |
| Financial features | My app doesn't provide any financial features |
| Health apps | My app doesn't provide any health features |
| News apps | No, if asked |
| Advertising ID | No, the app does not use an advertising ID |
