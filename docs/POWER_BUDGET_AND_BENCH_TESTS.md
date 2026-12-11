# Power budget and bench test plan

**Status:** Design estimates only. No physical current, range, battery, or charging tests have been completed. This document applies to bench development (project phases 1–2). Dog-worn field testing remains locked until phases 1–3 pass; see [PROJECT_STATUS.md](PROJECT_STATUS.md).

## 1. Hardware and operating assumptions

| Item | Assumption |
|---|---|
| Controller | Seeed Studio XIAO nRF52840 (non-Sense) |
| Radio | BLE peripheral; advertising while disconnected, connected to Garmin watch when in use |
| Battery | 1-cell 3.7 V nominal, 400 mAh LiPo (502535) |
| Vibration motor | ERM, nominal 100 mA while running |
| Vibration usage | 20 activations/hour, 1 second each (20 seconds/hour) |
| Other loads | Piezo buzzer, onboard LEDs, pullups, switch and leakage; **not included** in the numeric model |
| Usable battery capacity | 80% of nameplate = 320 mAh (a conservative planning allowance, not a measured discharge result) |

Note: The BOM specifies a **3 V motor**. Because the present pinout powers the motor from the LiPo rail, the motor may see as much as 4.2 V when the battery is full. Verify the motor's allowable voltage and PWM limiting strategy; do not assume 100 mA at all voltages. Also measure the **startup/stall** current, which may exceed the steady-state rating.

## 2. Vibration motor power

- Duty cycle = 20 seconds / 3,600 seconds = **0.00556 = 0.556%**
- Average motor current = 100 mA × 0.00556 = **0.556 mA**
- Motor consumption per day = 0.556 mA × 24 hours = **13.33 mAh/day**
- A 400 mAh cell could theoretically support the **motor alone** for 400 / 13.33 ≈ **30 days**; this ignores the MCU, BLE, cell cutoff and all other loads.

This is an **average-current** calculation. The power path and MOSFET must still handle at least the actual instantaneous motor current and startup transients.

## 3. BLE/MCU current scenarios and battery life

The nRF52840's low-power capability does not guarantee a given consumption for the assembled XIAO. Firmware sleep behavior, USB/debug state, LED activity, advertising interval, connection interval, peripheral initialization, and battery-measurement circuitry affect the board's actual draw.

The following MCU + BLE currents are **planning scenarios**, not verified board specifications:

- Optimized advertising: roughly **0.1–0.2 mA**.
- Optimized connected operation: roughly **0.15–0.5 mA**.
- Poorly optimized firmware or always-awake peripherals: **2–5 mA**, possibly more.

**Model**

- Usable capacity = 400 mAh × 0.80 = **320 mAh**
- Total average current = MCU/BLE average + **0.556 mA** motor average
- Estimated runtime (hours) = **320 mAh / total average current**
- Estimated runtime (days) = runtime (hours) / 24

| Average MCU + BLE | Average total including motor | Estimated runtime |
|---:|---:|---:|
| 0.10 mA | 0.656 mA | **20.3 days** |
| 0.25 mA | 0.806 mA | **16.5 days** |
| 0.50 mA | 1.056 mA | **12.6 days** |
| 1.00 mA | 1.556 mA | **8.6 days** |
| 2.00 mA | 2.556 mA | **5.2 days** |
| 5.00 mA | 5.556 mA | **2.4 days** |

**Design targets, pending measurement**

- Minimum acceptable target: **7 days**
- Working design target: **14 days**
- Stretch target: **21 days**
- A practical early estimate is **12–18 days** if MCU/BLE averages 0.15–0.5 mA during the actual use pattern and vibration remains as specified. This is **not a measured or guaranteed result**.

If the collar alternates between advertising and connected states, use a time-weighted MCU/BLE current:

**I_radio,avg = (t_adv × I_adv + t_conn × I_conn) / (t_adv + t_conn)**

Then add **0.556 mA** for the specified vibration schedule, plus buzzer, LED, leakage, and other loads. Battery capacity, discharge curves, cold weather, battery wear, and high-current voltage sag can change actual runtime.

## 4. Bench test equipment

- DMM; preferably a power analyzer or current logger that can capture BLE peaks and low-current averages.
- Current-limited bench supply and a known-good protected 1S LiPo.
- USB power meter or ammeter in series with the **pogo charging input**.
- Garmin Instinct 3 Tactical Solar (or a BLE test central for preliminary radio testing).
- Means to measure motor current at different battery voltages; log sheet below.

## 5. Bench test checklist

Use these as **initial acceptance targets**, to refine after prototypes are tested.

| Done | Test | Procedure | Initial acceptance target |
|---|---|---|---|
| [ ] | BLE range | Send repeated commands at 1, 5, 10 and 20 m, line-of-sight and with the assembled enclosure/orientation mimicking use. | Commands work at ≥10 m line-of-sight and ≥5 m obstructed; record actual pass/fail rate. |
| [ ] | BLE reconnection | Walk outside range and return 10 times; also power-cycle the collar and watch connection. | Reconnects without manual reset; no unintended motor activation. |
| [ ] | Motor current | Measure steady-state, startup and stall current at max PWM and intermediate PWM; repeat at 4.2 V and 3.5 V supply. | No brownouts or lost BLE connection; motor, MOSFET and battery remain inside rated electrical/thermal limits. |
| [ ] | Battery reading | Compare reported voltage with a DMM at ~4.2, ~3.8 and ~3.5 V; repeat with motor off and after vibration. | Target ±0.05 V after calibration; log any load-related sag. |
| [ ] | Pogo charging | Apply a regulated, current-limited 5 V input to the pogo contacts; monitor charge current, battery voltage and temperature. | Charge starts, regulates and terminates normally; no excessive heating. |
| [ ] | Connector robustness | Connect/disconnect repeatedly; examine polarity, misalignment, exposed-contact short risk and moisture/contamination. | No unintended shorts or overheating; reliable contact engagement. |
| [ ] | Idle power | Measure average battery-side current while advertising, connected, and sleeping (motor/buzzer off; USB removed). | Aim for <0.5 mA advertising/connected; document actual measurements. |
| [ ] | 24-hour endurance | Log battery and current over 24 h with 20 × 1 s buzzes per hour; include representative BLE traffic. | No resets, command failures, excessive heating or unexplained battery drain. Compare observed usage with model. |

**Phase boundary:** All the above are **bench tests**. Do not begin dog-worn field testing until the project phase lock is removed and the mechanical/electrical prototypes have passed validation.

## 6. Battery voltage measurement on XIAO

The current pin contract is [PINOUT.md](PINOUT.md):

- **P0.14** controls the onboard battery sensing divider; drive **LOW** to enable the reading.
- Read the ADC at **P0.31 (AIN7)**.
- The board's approximate divider scale is **battery voltage ≈ 2.96 × ADC input voltage**; confirm ADC gain/reference handling and calibrate against a multimeter.
- Do **not** drive P0.14 HIGH blindly: Seeed documents a possible P0.31 input-limit concern in this configuration during charging.
- Measure voltage with the motor off and preferably after a recovery interval; state of charge cannot be inferred accurately from an instantaneous loaded voltage alone.
- During current testing, include the battery-measurement duty cycle and any divider leakage in the observed MCU/BLE baseline.

A voltage-to-percentage lookup table should be calibrated for the actual LiPo cell after basic voltage reporting works.

## 7. Pogo-pin LiPo charging

Wiring in [PINOUT.md](PINOUT.md):

| Magnetic charge contact | XIAO connection |
|---|---|
| Positive from regulated 5 V charge source | **5V / VBUS input** |
| Negative | **GND** |

The **battery itself** connects to the XIAO's **BAT+ / BAT−** pads (through the specified power switch as designed). **Never connect 5 V directly to BAT+.** Check the actual PCB schematic, battery polarity, charger input path, and whether the slide-switch position permits charging before first power-up.

The XIAO's onboard LiPo charging circuit supports approximately **50 mA or 100 mA** charge current, selected through **P0.13** (per the project pinout: HIGH = 50 mA, LOW = 100 mA). Verify selection for the firmware and actual board revision.

For 400 mAh, charge time has a theoretical lower bound of:

- 400 / 50 ≈ **8 hours** at 50 mA
- 400 / 100 ≈ **4 hours** at 100 mA

Actual charge time will be longer due to the constant-voltage termination phase. Use a protected cell rated for the selected charge current. Confirm charger termination, battery temperature, and behavior with system loads attached. Charging should take place off the dog and with dry contacts.

## 8. Measurement log template

| Date / firmware | Condition | Battery voltage | Average current | Peak current | BLE range / result | Notes |
|---|---|---:|---:|---:|---|---|
| TBD | Advertising, motor off | — | — | — | — | USB removed |
| TBD | Connected, motor off | — | — | — | — | Actual Garmin link |
| TBD | Vibrate, full PWM | — | — | — | — | Startup and steady state |
| TBD | Battery sense enabled | — | — | — | — | Divider/leakage |
| TBD | Charging, 5 V pogo input | — | — | — | — | Log charger current and temperature |
| TBD | 24-hour representative run | — | — | — | — | 20 × 1 s vibrations/hour |

## 9. Sources and related repository documents

- [Seeed: XIAO nRF52840 getting started, charger and battery sensing](https://wiki.seeedstudio.com/XIAO_BLE/)
- [Seeed: charging/battery-sensing precautions](https://wiki.seeedstudio.com/battery_charging_considerations/)
- [Repository pinout](PINOUT.md) — wiring source of truth.
- [Repository BOM](BOM.md) — selected battery and motor.
- [Repository project status](PROJECT_STATUS.md) — prototype phases and untested hardware.

**Next actionable step:** Flash firmware and measure **advertising average current** and **connected average current** with the motor off. Those two readings dominate uncertainty in the runtime forecast.
