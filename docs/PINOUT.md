# Pinout — Seeed XIAO nRF52840

Source of truth for pins. Change firmware and this file together. Not yet verified on hardware.

| Pin | nRF pin | Function |
|---|---|---|
| D0 | P0.02 | Motor MOSFET gate (PWM) |
| D1 | P0.03 | Buzzer MOSFET gate (PWM tone, 2-4 kHz) |
| D2 | P0.28 | Button to GND (internal pull-up, wake from sleep) |
| 5V | — | Pogo + (charge input) |
| GND | — | Pogo −, MOSFET sources, button |
| BAT+ / BAT− (back pads) | — | LiPo through slide switch |
| — | P0.31 (AIN7) | Battery voltage, onboard divider |
| — | P0.14 | Divider enable, drive LOW to read |
| — | P0.13 | Charge current: HIGH = 50 mA, LOW = 100 mA |
| — | P0.26 / P0.30 / P0.06 | Onboard R / G / B LED |

Motor and buzzer: + side to BAT+ after the switch, − side to the MOSFET drain.
SS14 flyback diode across the motor; 100 µF cap from BAT+ to GND near the motor.
Gates: 100 Ω series, 100 kΩ pulldown.
