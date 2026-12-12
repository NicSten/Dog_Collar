# Phase 1 firmware

Bench prototype for the plain Seeed XIAO nRF52840. Uses the Seeed non-mbed Bluefruit core, pinned to 1.1.8, and Arduino CLI 1.2.2. Arduino CLI is the handoff's alternative to PlatformIO; PlatformIO compatibility has not been established.

## Build

```sh
python -m pip install adafruit-nrfutil==0.5.3.post16
URL=https://files.seeedstudio.com/arduino/package_seeeduino_boards_index.json
arduino-cli core update-index --additional-urls "$URL"
arduino-cli core install Seeeduino:nrf52@1.1.8 --additional-urls "$URL"
arduino-cli compile --fqbn Seeeduino:nrf52:xiaonRF52840 --output-dir build firmware/phase1
# Bench logging build:
arduino-cli compile --fqbn Seeeduino:nrf52:xiaonRF52840 --build-property compiler.cpp.extra_flags=-DBENCH_LOG=1 --output-dir build-bench firmware/phase1
g++ -std=c++11 -Wall -Wextra -Werror firmware/tests/test_command.cpp -o /tmp/collar-test && /tmp/collar-test
```

Double-tap reset to enter bootloader mode. If compilation produces a UF2, copy it to the bootloader drive. Alternatively use Arduino CLI upload with the correct port and FQBN. Do not flash until both CI builds pass.

## Bench procedure

Start with actuator loads disconnected and a current-limited supply. Confirm gate outputs idle low, battery ADC accuracy and charging configuration. Connect using nRF Connect on a phone, locate the documented service and write hex bytes with response:

- 01 4B 03: short low-intensity vibration.
- 02 4B 05: tone.
- 03 4B 03: tone, gap, vibration.
- 00 00 00: stop.
- 01 FF FF: duration clamp; test with dummy load first.
- Disconnect during activation: output must stop.

Then test the actual Garmin watch. See ../docs/POWER_BUDGET_AND_BENCH_TESTS.md for measurements. No animal use until phase 4 is explicitly unlocked.

## Known limitations and checks

- Compilation and hardware validation are not yet confirmed.
- Tone uses fixed 50% duty; nonzero intensity does not alter tone duty in this first implementation.
- Motor PWM cap 180/255 is provisional; verify peak voltage, stall current and thermal limits.
- Battery divider factor 2.96, ADC reference and percentage lookup need calibration.
- 100 mA charging requires a compatible protected cell; verify actual board and cell ratings.
- Connection parameters, idle draw, BLE pairing, and actual buzzer frequency need bench confirmation.
- Optional button omitted; open BLE writes are for bench use only. Add authorized control and evaluate repeated-command limits before field use.
- The handoff's feature flags are in phase1/src/phases.h; Arduino sketch layout differs from the proposed PlatformIO layout.
