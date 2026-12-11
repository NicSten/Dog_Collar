# Dog Collar — Garmin Connect IQ watch app (Phase 2)

Source for a Garmin Instinct 3 Tactical Solar watch app controlling a Seeed XIAO nRF52840 BLE collar. **Not yet compiled or tested on real hardware.**

## BLE protocol

The UUIDs and intensity mapping are defined in [../docs/GATT_PROFILE.md](../docs/GATT_PROFILE.md) and must match the collar firmware.

- Service: `4c5a0001-8a3e-4d2b-9f6c-1e7b2c3d4e5f`
- Command (write with response): `4c5a0002-8a3e-4d2b-9f6c-1e7b2c3d4e5f`
- Battery (read/notify): `4c5a0003-8a3e-4d2b-9f6c-1e7b2c3d4e5f`
- Command bytes: `[mode, intensity, duration_100ms]`
- Intensity: levels **1–10** mapped to PWM command byte **55 + level × 20**, giving 75–255.

## Controls

| Watch input | Action | BLE command |
| --- | --- | --- |
| GPS / START single tap | Short vibration (300 ms) | `[1, intensity, 3]` |
| GPS / START double tap (380 ms) | Long vibration (1.5 s) | `[1, intensity, 15]` |
| BACK / SET | Tone (500 ms) | `[2, intensity, 5]` |
| UP / MENU | Raise intensity level | No immediate write |
| DOWN / ABC | Lower intensity level | No immediate write |
| BACK / SET double tap | Exit app | First tap may play tone |

## Build and validation

1. Install Garmin Connect IQ SDK Manager and Monkey C extension for VS Code.
2. Open `watch-app/`, choose your Instinct 3 Solar product profile, and verify the manifest product ID. The included profile is the 45 mm Solar profile and is **not validated for the 50 mm watch**.
3. Compile with the installed SDK; run the UI in the Garmin simulator.
4. Enable BLE secure pairing/bonding, matching custom GATT service, and active advertising on the collar firmware.
5. Bench-test connection, command bytes, battery percentage, intensity mapping, loss-of-link, and reconnection with a dummy load before any animal use.

The app performs BLE operations only while open. It does not queue or replay commands after disconnection. The firmware must clamp output duration and implement its own hard-off deadline regardless of BLE state. Garmin SDK compilation and physical watch/collar testing remain outstanding.

API: https://developer.garmin.com/connect-iq/api-docs/Toybox/BluetoothLowEnergy.html
