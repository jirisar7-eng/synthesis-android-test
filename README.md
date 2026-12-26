# SYNTHESIS | Android test

Workflow pro testování APK v Android emulátoru na GitHubu: mobil i tablet,
obě orientace, instalace, screenshoty a logy jako důkaz (artifacts běhu).

## Bezpečnost

- V repu není žádná URL serveru, žádné tajemství ani token. URL APK a jeho
  SHA-256 se zadávají až při ručním spuštění (`workflow_dispatch`).
- Workflow má jen `permissions: contents: read` a žádné secrets nepotřebuje.
- Vstup `apk_url` je vidět v logu běhu. Pokud URL nemá být veřejná, použijte
  soukromé repo (free účet má měsíční limit minut Actions; veřejné repo je
  bez limitu, ale logy i artifacts jsou veřejné).
- Screenshoty a logcat se ukládají jako artifacts na 14 dní. Aplikaci
  testujte bez přihlášení a bez osobních údajů, ať v důkazech nic citlivého
  není.

## Jak spustit

1. Obsah tohoto balíčku nahrajte do zvoleného GitHub repa (soubory
   `.github/workflows/android-emulator-test.yml`, `scripts/`, `tests/`).
2. V záložce Actions vyberte „Android emulator test (APK)“ → Run workflow.
3. Vyplňte `apk_url`, `apk_sha256` a `package_id`.
4. Po doběhnutí stáhněte artifacts `android-mobil-…` a `android-tablet-…`:
   `summary.txt`, screenshoty na výšku/na šířku, `logcat.txt`,
   `install.txt`, `aapt-badging.txt`, `aapt-permissions.txt`.

## Co workflow ověřuje

- Stažení APK a shoda SHA-256 (při neshodě běh padá ještě před emulátorem).
- `aapt dump badging` a oprávnění balíčku.
- Dva emulátory (API 34, google_apis, x86_64): profil `pixel_6` (mobil) a
  `pixel_tablet` (tablet), `fail-fast: false`, takže běží oba i při pádu
  jednoho.
- Instalace (`adb install -r`, musí vrátit Success), spuštění launcher
  aktivity, proces běží, screenshot na výšku, rotace na šířku, screenshot,
  proces běží i po rotaci, v logcatu není FATAL EXCEPTION aplikace.

## Lokální ověření bez emulátoru

`tests/mock-adb.sh` je falešné `adb`; s ním jde ověřit logika
`scripts/run-emulator-test.sh` (pořadí příkazů, rotace, screenshoty,
detekce pádu přes `MOCK_FATAL=1`) bez GitHubu i bez emulátoru. Skutečný běh
v emulátoru tím ale ověřený není – ten prokáže až první běh na GitHubu.
