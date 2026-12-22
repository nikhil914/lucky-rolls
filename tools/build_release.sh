#!/usr/bin/env bash
# Builds the Google Play bundle with the "Android Play" preset (Gradle build,
# Android App Bundle, target SDK 36).
# Usage: tools/build_release.sh [out.aab]   (set GODOT if it is not on PATH)
#
# Needs Godot 4.6.3 with its Android export templates, an Android SDK and
# JDK 17 set in Editor Settings > Export > Android (or ANDROID_HOME and
# JAVA_HOME on a fresh machine). The Android build template is installed into
# android/ on the first run.
#
# The upload key comes only from the environment:
#   GODOT_ANDROID_KEYSTORE_RELEASE_PATH      keystore file
#   GODOT_ANDROID_KEYSTORE_RELEASE_USER      key alias
#   GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD  keystore password (the key must use the same one)
# Without them the script stops. PLAY_BUILD=check runs the same release export
# signed with a throwaway key, checks the signature, then deletes the bundle and
# the key, so nothing that could become the Play upload key is left behind.
#
# The version name is config/version in project.godot and the version code is
# derived from it (1.2.1 becomes 10201), so bump only config/version.
# The GUT suite and boot check run first; SKIP_TESTS=1 skips them.
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT=${GODOT:-godot}
out=${1:-build/lucky-rolls.aab}
mode=${PLAY_BUILD:-release}
preset="Android Play"

case "$mode" in
  release | check) ;;
  *) echo "PLAY_BUILD must be release or check, got '$mode'" >&2; exit 1 ;;
esac

if [ "$mode" = check ]; then
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  keytool -genkeypair -noprompt -keystore "$tmp/check.keystore" -storetype PKCS12 \
    -storepass checkonly -keypass checkonly -alias check \
    -keyalg RSA -keysize 2048 -validity 1 -dname "CN=Export check" > /dev/null
  export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="$tmp/check.keystore"
  export GODOT_ANDROID_KEYSTORE_RELEASE_USER=check
  export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD=checkonly
  out="$tmp/check.aab"
fi

if [ "$mode" = release ]; then
  missing=()
  for var in GODOT_ANDROID_KEYSTORE_RELEASE_PATH GODOT_ANDROID_KEYSTORE_RELEASE_USER GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD; do
    if [ -z "${!var:-}" ]; then missing+=("$var"); fi
  done
  if [ ${#missing[@]} -gt 0 ]; then
    echo "No upload key. Set ${missing[*]}." >&2
    echo "To only check that the export works, run with PLAY_BUILD=check." >&2
    exit 1
  fi
  if [ ! -f "$GODOT_ANDROID_KEYSTORE_RELEASE_PATH" ]; then
    echo "Keystore not found: $GODOT_ANDROID_KEYSTORE_RELEASE_PATH" >&2
    exit 1
  fi
fi

# A release export fails when debug keystore variables are set in the same shell.
for var in GODOT_ANDROID_KEYSTORE_DEBUG_PATH GODOT_ANDROID_KEYSTORE_DEBUG_USER GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD; do
  if [ -n "${!var:-}" ]; then
    echo "Unset $var for a release build." >&2
    exit 1
  fi
done

version=$(sed -n 's/^config\/version="\(.*\)"$/\1/p' project.godot)
IFS=. read -r major minor patch <<< "${version%%-*}"
if ! [[ "$major" =~ ^[0-9]+$ && "$minor" =~ ^[0-9]+$ && "${patch:-0}" =~ ^[0-9]+$ ]] \
  || [ $((10#$minor)) -gt 99 ] || [ $((10#${patch:-0})) -gt 99 ]; then
  echo "config/version '$version' must look like 1.2.3 with minor and patch below 100" >&2
  exit 1
fi
code=$((10#$major * 10000 + 10#$minor * 100 + 10#${patch:-0}))

# Both presets carry the same version code, so the APK and the bundle always match.
sed -i "s/^version\/code=.*/version\/code=$code/" export_presets.cfg
echo "Version $version, code $code"

if [ "${SKIP_TESTS:-}" != 1 ]; then
  GODOT="$GODOT" tools/test.sh
fi

mkdir -p "$(dirname "$out")"
rm -f "$out"
"$GODOT" --headless --path . --import > /dev/null 2>&1 || true
"$GODOT" --headless --path . --install-android-build-template --export-release "$preset" "$out"
test -s "$out"
if ! jarsigner -verify "$out" > /dev/null; then
  echo "$out is not signed" >&2
  exit 1
fi
keytool -printcert -jarfile "$out" | sed -n '1,3p'

# What the bundle declares: the listing and the data safety answers depend on it.
manifest=$(mktemp)
unzip -p "$out" base/manifest/AndroidManifest.xml > "$manifest"
target=$(grep -aoP 'targetSdkVersion\x1a\x02\K[0-9]{2}' "$manifest" | head -1 || true)
permissions=$(grep -aoE '[A-Za-z0-9_.]+\.permission\.[A-Z_]+' "$manifest" | sort -u || true)
rm -f "$manifest"
echo "Target SDK ${target:-unknown}. Permission names in the manifest:"
echo "$permissions"
if [ "$target" != 36 ]; then
  echo "Expected target SDK 36" >&2
  exit 1
fi
if grep -qE 'INTERNET|AD_ID|ACCESS_NETWORK_STATE' <<< "$permissions"; then
  echo "The bundle asks for network or advertising access, which the store answers rule out" >&2
  exit 1
fi
if [ "$mode" = check ]; then
  echo "Export check passed, bundle and throwaway key deleted."
else
  echo "$out"
fi
