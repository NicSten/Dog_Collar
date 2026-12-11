# Firmware (phase 1 — not written yet)

Target: Seeed XIAO nRF52840, PlatformIO + Adafruit Bluefruit (Arduino).
Must implement `docs/GATT_PROFILE.md` on the pins in `docs/PINOUT.md`:
PWM motor on D0, 2-4 kHz tone on D1, wake button on D2, battery % on P0.31 with P0.14 low,
slow advertising interval, sleep between commands.

Full spec for whoever writes it: [docs/FIRMWARE_PHASE1_HANDOFF.md](../docs/FIRMWARE_PHASE1_HANDOFF.md)
