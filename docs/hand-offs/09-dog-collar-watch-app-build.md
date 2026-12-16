# Hand-off: Dog collar, compile the Garmin watch app

- **Project:** Garmin dog collar (Instinct 3 watch app → XIAO nRF52840 collar over BLE)
- **Repo:** github.com/NicSten/Dog_Collar (public). Branch + PR. Repo rule: PRs merge once checks pass.
- **Size:** S–M. Needs the Garmin Connect IQ SDK, so run it in Claude Code on Nic's PC where the SDK is (or can be) installed.

## Goal
`watch-app/` compiles for the Instinct 3 Solar and runs in the Garmin simulator. This is phase 2 in `docs/PROJECT_STATUS.md`.

## Current state (checked Dec 15, 2026)
- Phase 1 collar firmware is in PR #4 (`phase1-firmware`), all checks green, still open on Dec 15 and waiting for Nic to merge.
- Watch app source in `watch-app/` (Monkey C), never compiled. Manifest targets the 45 mm Instinct 3 Solar; not checked for the 50 mm model.
- Contract between watch and collar: `docs/GATT_PROFILE.md` (UUIDs, `[mode, intensity, duration_100ms]`, intensity 55 + level×20).

## Steps
1. Read `AGENTS.md` and `docs/PROJECT_STATUS.md`.
2. Ask Nic which Instinct 3 size he has (45 or 50 mm) if it isn't already in the repo, and set the product in `manifest.xml`.
3. With the Connect IQ SDK, build: `monkeyc -f watch-app/monkey.jungle -d <product> -o bin/collar.prg -y <developer_key>` (make a local developer key; never commit it).
4. Fix compile errors without changing the GATT contract. If a contract change is truly needed, change `docs/GATT_PROFILE.md` and the firmware in the same PR.
5. Run in the simulator; check the button map in `watch-app/README.md`.
6. Optional: a CI job that builds the app, only if the SDK can be installed in Actions without a sign-in or accepting terms on Nic's behalf.

## Done when
- The app builds with zero errors and opens in the simulator; screenshots in the PR.

## Don't touch
- Phase 4 (field test on the dog) stays locked. No claims of BLE working until bench-tested with the real watch and collar.
- If the SDK download needs a Garmin account login or license acceptance, stop: that's Nic's.

## Report back
PR link, warnings left, and what the simulator can't test (real BLE pairing).
