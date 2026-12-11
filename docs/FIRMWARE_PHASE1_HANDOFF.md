# Phase 1 firmware handoff

Goal: collar firmware for the Seeed XIAO nRF52840 (plain, not Sense) that the existing watch app in
`watch-app/` can find, connect to and drive on the bench. Nothing in this doc has been tested on real hardware.

Read first: `docs/GATT_PROFILE.md` (contract with the watch), `docs/PINOUT.md` (pins),
`docs/POWER_BUDGET_AND_BENCH_TESTS.md` (current targets and bench checklist).

## Scope

In phase 1:

- BLE peripheral advertising as `DogCollar` with the service UUID in the advertising packet
- Command characteristic: vibrate, tone, tone-then-vibrate, stop
- Battery characteristic: read + notify, percent 0-100
- Low-power idle between commands
- Serial debug output in a bench build only

Not in phase 1: OTA updates, multiple collars, LoRa, any app other than the existing watch app.

## Layout (phases visible in code, per AGENTS.md)

```
firmware/
  platformio.ini            envs: phase1, phase1_bench (serial logging), native (host tests)
  include/phases.h          FEATURE_BLE, FEATURE_MOTOR, FEATURE_TONE, FEATURE_BATTERY = phase 1
  include/pins.h            from docs/PINOUT.md, nothing hard-coded elsewhere
  include/gatt.h            UUIDs and constants from docs/GATT_PROFILE.md
  src/main.cpp
  src/command.{h,cpp}       parses and validates the 3-byte command; no Arduino deps, so host-testable
  src/actuators.{h,cpp}     motor PWM, buzzer tone, sequencing, auto-stop
  src/battery.{h,cpp}       ADC read, voltage to percent
  test/test_command/        native unit tests
.github/workflows/firmware.yml   native tests + build every env
```

## Toolchain

Use the Adafruit Bluefruit API (Seeed's non-mbed "Seeed nRF52 Boards" core). The stock PlatformIO
nordicnrf52 platform does not list the XIAO nRF52840 with that core, so getting a reproducible
PlatformIO build is the first task. Pin the platform/core versions you use. If PlatformIO can't be made
to work cleanly, build with `arduino-cli` and the Seeed nRF52 core in CI instead, and say so in the README.
CI must build every env; a green build is the phase 1 bar for merging.

## Behavior

**Commands** (`[mode, intensity, duration]`, write with response):

- Reject any write that isn't exactly 3 bytes, or has mode > 3. Log it in the bench build.
- Mode 0 stops everything immediately.
- A new command cancels the one running and starts fresh.
- Clamp duration to 30 units (3.0 s), so a bad packet can't leave the motor running.
- Intensity 0 = no output. The watch sends 75-255.
- Mode 3: tone for `duration`, a 100 ms gap, then vibrate for `duration`.
- Stop all outputs when the watch disconnects.
- Time everything with `millis()` from the main loop, not `delay()`, so a stop can interrupt.

**Motor (D0):** PWM through the AO3400. The motor is rated 3 V but sits on the battery rail (up to 4.2 V).
Scale duty as `duty = intensity * MOTOR_MAX_DUTY / 255` with `MOTOR_MAX_DUTY` set for about 3 V average at
full charge (~180/255 at 4.2 V). Ideally, scale it by the measured battery voltage. Keep it as a constant in `pins.h` or `phases.h`.

**Buzzer (D1):** passive piezo through the second AO3400. Square wave at about 2.7 kHz (check the part's
resonant frequency). Intensity sets the duty cycle, 50 % max.

**Battery:**

- Keep P0.14 driven LOW permanently. It enables the divider to P0.31, and leaving it high can put
  battery voltage on P0.31. The divider leak is a few µA.
- Read P0.31 (AIN7) with an internal reference. Average 8 samples, and don't sample while the motor runs (sag).
- Map the reading to percent with a LiPo resting-voltage table: 4.20 V = 100 %, 3.30 V = 0 %. Clamp to 0-100.
- Notify every 60 s while connected, and whenever the value moves by 2 % or more.
- Drive P0.13 LOW for 100 mA charge current.

**BLE:**

- Advertising: fast (~100 ms) for 30 s after boot or disconnect, then slow (~1 s).
- Connection: request an interval of about 50-100 ms with some slave latency. Measure the
  command-to-motor delay (target < 300 ms) and the idle current, then tune.
- The watch app calls `pairDevice()`. Allow connection without bonding, and with Just Works if the watch
  asks for it. Don't require a passkey (the collar has no display).
- One connection at a time. Restart advertising on disconnect.

**Power:**

- No `Serial` and no LEDs in the `phase1` env. LEDs are OK in `phase1_bench`.
- Let the core idle the CPU between events (FreeRTOS idle / `waitForEvent`). There's no deep sleep in
  phase 1, because advertising has to keep running.
- Target from the power budget: ≤ 0.5 mA average while connected and idle.

**Button (D2):** not decided yet. The enclosure has no button hole. Support it behind
`FEATURE_BUTTON` (off in phase1): a long press clears bonds and restarts advertising. Nothing may depend on it.

## Host tests (native env)

- Command parser: valid modes, bad lengths, mode > 3, duration clamp, intensity 0
- Sequencing: mode 3 timeline, a new command preempting the running one, stop, auto-stop at end
- Battery: voltage-to-percent table endpoints and clamping
- Motor duty scaling stays ≤ `MOTOR_MAX_DUTY`

## Done when

1. CI is green: native tests plus builds of `phase1` and `phase1_bench`.
2. `firmware/README.md` covers how to build and flash (UF2 drag-and-drop or `pio run -t upload`) and which core versions are pinned.
3. `docs/PROJECT_STATUS.md` phase 1 row says "builds in CI, not tested on hardware".
4. The PR lists every assumption that needs a bench check: motor max duty, buzzer frequency, battery table, connection parameters.

Bench validation (Nic, after merge): run the phase 1 and 2 items in `docs/POWER_BUDGET_AND_BENCH_TESTS.md`
with the real watch. Expected order: nRF Connect phone app first (write raw commands), then the watch.
