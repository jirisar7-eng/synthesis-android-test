#!/usr/bin/env bash
# Falesne adb pro lokalni overeni logiky run-emulator-test.sh bez emulatoru.
# Kazde volani zapise do $MOCK_ADB_LOG. MOCK_FATAL=1 prida do logcatu pad aplikace.
echo "adb $*" >> "${MOCK_ADB_LOG:?chybi MOCK_ADB_LOG}"
case "$*" in
  "wait-for-device") ;;
  "shell getprop sys.boot_completed") echo 1 ;;
  "shell wm size") echo "Physical size: 1080x2400" ;;
  "shell wm density") echo "Physical density: 420" ;;
  "shell getprop ro.build.version.release") echo 14 ;;
  install*) echo "Performing Streamed Install"; echo "Success" ;;
  "shell pm path "*) echo "package:/data/app/mock/base.apk" ;;
  "logcat -c") ;;
  "shell monkey "*) echo "Events injected: 1" ;;
  "shell pidof "*) echo 4242 ;;
  "exec-out screencap -p") printf '\211PNG\r\n\032\nmock-screenshot' ;;
  "shell settings put "*) ;;
  "logcat -d")
    if [ "${MOCK_FATAL:-0}" = "1" ]; then
      echo "FATAL EXCEPTION: main"
      echo "Process: cz.tatovacesta.synthesis.dashboard, PID: 4242"
    else
      echo "I ActivityManager: Start proc 4242 mock"
    fi
    ;;
  *) echo "mock-adb: necekane volani: $*" >&2; exit 1 ;;
esac
