# Project status

Last updated 2026-12-11.

## Phases

| # | Phase | Status |
|---|---|---|
| 1 | Collar firmware on the bench (BLE, motor, buzzer, battery) | Firmware source and CI added; builds and hardware not yet verified |
| 2 | Watch app in repo, end-to-end bench test watch → collar | Source added to `watch-app/`; not compiled or bench-tested |
| 3 | Enclosure printed, fit-checked, seal tested | Model done and renders; not printed |
| 4 | Field test on the dog: range, battery life, comfort | Locked until 1-3 pass |

## Done

- Architecture: Connect IQ app on the Garmin Instinct 3 Tactical Solar (BLE central) → XIAO nRF52840 on the collar (BLE peripheral). Yard range, roughly 20-50 m.
- GATT profile: `docs/GATT_PROFILE.md`
- Pinout: `docs/PINOUT.md`
- BOM: `docs/bom.csv` → `docs/BOM.md`
- Enclosure: `mechanical/source/collar_enclosure.scad`. Outer 57.6 × 38.6 × 17.5 mm (66.4 mm over lugs). All asserts pass; CI exports STLs.

## Not tested on real hardware

Everything. No part has been built, flashed, printed or worn.

## Known gaps

- Firmware source added; the watch app uses the UUIDs and 1–10 level mapping in `docs/GATT_PROFILE.md`.
- Watch app source is now under `watch-app/`. Garmin SDK compilation and the watch target (`instinct3solar45mm`) is confirmed correct. Test real BLE pairing, GATT traffic, control mapping, battery notifications, and reconnect behavior.
- Enclosure has no opening for the D2 wake/reset button. Either add a sealed button or wake on pogo-pin power / BLE only.
- Motor size in the model (6 × 10 mm) must be checked against the motor actually bought.
