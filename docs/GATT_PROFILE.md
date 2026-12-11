# Collar GATT profile

Shared contract between `firmware/` and `watch-app/`. Change both sides together.

- Advertised name: `DogCollar` (put the service UUID in the advertising packet)
- Service: `4c5a0001-8a3e-4d2b-9f6c-1e7b2c3d4e5f`
- Command characteristic (write, with response): `4c5a0002-8a3e-4d2b-9f6c-1e7b2c3d4e5f`
  - 3 bytes: `[mode, intensity 0-255, duration in 100 ms units]`
  - mode: 0 stop, 1 vibrate, 2 tone, 3 tone then vibrate
- Battery characteristic (read + notify, CCCD): `4c5a0003-8a3e-4d2b-9f6c-1e7b2c3d4e5f`
  - 1 byte, percent 0-100

Watch app sends intensity as `55 + level*20` (level 1-10 → 75-255).
Short vibe = 3 (0.3 s), long vibe = 15 (1.5 s), tone = 5 (0.5 s).
