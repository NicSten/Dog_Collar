// Must match docs/GATT_PROFILE.md and the nRF52840 firmware.
module CollarConfig {
    const SERVICE_UUID = "4c5a0001-8a3e-4d2b-9f6c-1e7b2c3d4e5f";
    const COMMAND_UUID = "4c5a0002-8a3e-4d2b-9f6c-1e7b2c3d4e5f";
    const BATTERY_UUID = "4c5a0003-8a3e-4d2b-9f6c-1e7b2c3d4e5f";

    const SHORT_UNITS = 3;  // 300 ms
    const LONG_UNITS = 15;  // 1,500 ms
    const TONE_UNITS = 5;   // 500 ms

    // docs/GATT_PROFILE.md: intensityByte = 55 + level*20.
    const MIN_LEVEL = 1;
    const MAX_LEVEL = 10;
    const INITIAL_LEVEL = 1;
    const PWM_BASE = 55;
    const PWM_STEP = 20;
}
