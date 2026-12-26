#!/usr/bin/env bash
# Instalace APK do beziciho emulatoru, spusteni, screenshot na vysku i na sirku,
# logcat a kontrola, ze proces zije a v logu neni FATAL EXCEPTION aplikace.
# Pouziti: run-emulator-test.sh <apk> <package_id> <profil> <vystupni_adresar>
set -euo pipefail

APK="${1:?chybi cesta k APK}"
PACKAGE_ID="${2:?chybi package_id}"
PROFILE="${3:?chybi profil (mobil/tablet)}"
OUT="${4:?chybi vystupni adresar}"
mkdir -p "$OUT"
SUMMARY="$OUT/summary.txt"
: > "$SUMMARY"

log() { echo "$*" | tee -a "$SUMMARY"; }

log "profil=$PROFILE package=$PACKAGE_ID"
log "start=$(date -u +%Y-%m-%dT%H:%M:%SZ)"

adb wait-for-device
# Cekej na dokonceni bootu (max ~5 minut).
booted=""
for _ in $(seq 1 60); do
  if [ "$(adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = "1" ]; then
    booted=1
    break
  fi
  sleep 5
done
[ -n "$booted" ] || { log "FAIL emulator nedokoncil boot"; exit 1; }
log "boot_completed=1"
adb shell wm size | tr -d '\r' | tee -a "$SUMMARY"
adb shell wm density | tr -d '\r' | tee -a "$SUMMARY"
adb shell getprop ro.build.version.release | tr -d '\r' | sed 's/^/android=/' | tee -a "$SUMMARY"

adb install -r "$APK" | tee "$OUT/install.txt"
grep -q "Success" "$OUT/install.txt" || { log "FAIL instalace"; exit 1; }
log "install=Success"
adb shell pm path "$PACKAGE_ID" | tr -d '\r' | tee -a "$SUMMARY"

adb logcat -c || true
# Spusteni launcher aktivity bez znalosti jejiho nazvu.
adb shell monkey -p "$PACKAGE_ID" -c android.intent.category.LAUNCHER 1 > "$OUT/launch.txt" 2>&1
sleep 8

PID="$(adb shell pidof "$PACKAGE_ID" 2>/dev/null | tr -d '\r' || true)"
[ -n "$PID" ] || { log "FAIL proces po spusteni nebezi"; adb logcat -d > "$OUT/logcat.txt" || true; exit 1; }
log "pid=$PID"

screenshot() {
  local name="$1"
  adb exec-out screencap -p > "$OUT/$name"
  [ -s "$OUT/$name" ] || { log "FAIL prazdny screenshot $name"; exit 1; }
  log "screenshot=$name bytes=$(wc -c < "$OUT/$name" | tr -d ' ')"
}

# Na vysku.
adb shell settings put system accelerometer_rotation 0
adb shell settings put system user_rotation 0
sleep 3
screenshot "${PROFILE}-na-vysku.png"

# Na sirku.
adb shell settings put system user_rotation 1
sleep 3
screenshot "${PROFILE}-na-sirku.png"

# Zpet na vysku, ať emulator nezustane otoceny.
adb shell settings put system user_rotation 0
adb shell settings put system accelerometer_rotation 1

PID2="$(adb shell pidof "$PACKAGE_ID" 2>/dev/null | tr -d '\r' || true)"
[ -n "$PID2" ] || { log "FAIL proces po rotaci nebezi"; adb logcat -d > "$OUT/logcat.txt" || true; exit 1; }
log "pid_po_rotaci=$PID2"

adb logcat -d > "$OUT/logcat.txt"
if grep -A 5 "FATAL EXCEPTION" "$OUT/logcat.txt" | grep -q "$PACKAGE_ID"; then
  log "FAIL FATAL EXCEPTION aplikace v logcatu"
  exit 1
fi
log "fatal_exception=ne"
log "vysledek=PASS"
log "konec=$(date -u +%Y-%m-%dT%H:%M:%SZ)"
