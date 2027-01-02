# Google Play release

Everything needed to put Lucky Rolls on Google Play.

- [listing.md](listing.md): store listing text, category, contact, graphics list
- [app-content.md](app-content.md): privacy policy, data safety, content rating and audience answers
- [release-notes.txt](release-notes.txt): release notes for the first Play release (500 characters at most)
- [graphics/](graphics): icon, feature graphic, phone screenshots
- Privacy policy: https://nikhil914.github.io/lucky-rolls/privacy/

## Before the first upload

1. [x] **Repository public and signing secrets set** (23 December 2026): `RELEASE_KEYSTORE_BASE64`, `RELEASE_KEY_ALIAS`, `RELEASE_KEYSTORE_PASSWORD`, `RELEASE_KEY_PASSWORD`. The certificate is `CN=Lucky Rolls, O=Red Brick Dev`, SHA-256 `EB:B1:E8:67:...:FF:E0:DA`. It is a new key, not the one that signed 1.0.0.
2. [ ] **Back up the key.** Keep the `.jks` file and its password somewhere safe outside this repository. The first bundle you upload makes it the Play upload key.
3. [ ] **Build.** Merge the pull request, then Actions > Release > Run workflow on `main`, tag `v1.4.0`, build `release`. The release then holds `lucky-rolls-1.4.0.apk` and `lucky-rolls-1.4.0.aab`. If only a `-debug.apk` appears, the secrets are missing. Untick publish to get the files on the run page without making a release.
4. [ ] **Try the APK on a phone.** Play one run, use the back gesture in a game and on the title, open Settings > Privacy and credits and its link, and look at the launcher icon.

On your own PC, with Godot 4.6.3 and its export templates, an Android SDK and JDK 17:

```sh
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH=/path/to/release.keystore
export GODOT_ANDROID_KEYSTORE_RELEASE_USER=<key alias>
export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD=<keystore password>
GODOT=/path/to/godot tools/build_release.sh      # tests, then build/lucky-rolls.aab
```

`PLAY_BUILD=check tools/build_release.sh` runs the same export with a throwaway key and deletes the result. Never upload a bundle signed with any key but the real one.

`tools/build_release.sh` also runs `tools/check_bundle.py` on the finished bundle. It checks the package, version, target SDK, permissions and 16 KB alignment, and stops the build if one is wrong.

The version code comes from `config/version` (1.4.0 becomes 10400), so every Play upload needs a higher `config/version` than the last.

New releases go to internal testing by themselves, unless **play** is unticked in the Release workflow. See [play-upload.md](play-upload.md). 1.3.0 went there on 28 December 2026.

## Steps in Play Console

These need you, in the browser. Do them in order.

1. [ ] **Create app.** Name "Lucky Rolls: Dice Roguelite", package `com.redbrickdev.luckyrolls` if asked, default language English (United States), type Game, Free. A free app cannot become paid later. Accept the declarations and the Play App Signing terms.
2. [ ] **App content.** Fill in each section from [app-content.md](app-content.md). Read the note on simulated gambling first.
3. [ ] **Store settings and listing.** Text, category and contact details from [listing.md](listing.md). From [graphics/](graphics): `icon-512.png`, `feature-graphic.png`, then `screenshot-1` to `screenshot-6` in order, with the alt text from listing.md.
4. [ ] **Closed test.** Testing > Closed testing > create a release. Accept Play App Signing, upload the `.aab`, paste [release-notes.txt](release-notes.txt), pick countries, add testers and share the opt-in link.
   - Personal accounts created after 13 November 2023 need at least 12 testers opted in for 14 days in a row. Invite 15 or more, since some drop out. Internal testing does not count.
   - Other accounts can skip to step 6.
5. [ ] **Apply for production.** After the 14 days: Dashboard > Apply for production, and answer the questions about the test. Google says the review usually takes seven days or less.
6. [ ] **Production release.** Production > Create new release, the same or a newer `.aab`, countries, send for review.

The 1.0.0 APK has to be uninstalled before 1.4.0 goes on, because the key is different. An APK installed from GitHub also has to be uninstalled before the Play version goes on, because Google signs the Play version with its own key. Progress in the old copy is lost.

## Play rules checked

Checked on 22 December 2026.

| Rule | Lucky Rolls | Source |
| --- | --- | --- |
| New apps target Android 16 (API 36) since 31 August 2026 | Target SDK 36 | [Target API level](https://support.google.com/googleplay/android-developer/answer/11926878) |
| 16 KB memory pages, since 1 November 2025 | 64-bit libraries in the exported APK are aligned to 16 KB | [16 KB pages](https://android-developers.googleblog.com/2025/05/prepare-play-apps-for-devices-with-16kb-page-size.html) |
| Android App Bundle | **Android Play** preset, built and checked on 23 December 2026 | [Create a release](https://support.google.com/googleplay/android-developer/answer/9859348) |
| Closed test for new personal accounts | Step 4 | [Testing requirements](https://support.google.com/googleplay/android-developer/answer/14151465) |
| Release notes up to 500 characters | Within limit | [Create a release](https://support.google.com/googleplay/android-developer/answer/9859348) |
| Name 30, short description 80, full description 4000 characters | 27, 80 and about 1,600 | [Store listing](https://support.google.com/googleplay/android-developer/answer/9859152) |
| Data safety form, also when nothing is collected | Answers ready | [Data safety](https://support.google.com/googleplay/android-developer/answer/10787469) |
| Target audience matches the app and its listing | 13 and over | [Target audience](https://support.google.com/googleplay/android-developer/answer/9867159) |
| Financial and health declarations, for every app | Answers ready | [Financial](https://support.google.com/googleplay/android-developer/answer/13849271), [Health](https://support.google.com/googleplay/android-developer/answer/14738291) |
| Accurate content rating answers | [app-content.md](app-content.md) | [Content ratings](https://support.google.com/googleplay/android-developer/answer/9859655) |
| No real-money gambling | No stakes, purchases or prizes | [Gambling policy](https://support.google.com/googleplay/android-developer/answer/9877032) |
| Icon, feature graphic and screenshot sizes | All in graphics/ | [Preview assets](https://support.google.com/googleplay/android-developer/answer/9866151) |
| Privacy policy on the listing and in the app | Public page, and in Settings | [User data](https://support.google.com/googleplay/android-developer/answer/10144311) |
