import Toybox.BluetoothLowEnergy as Ble;
import Toybox.System;
import Toybox.WatchUi;

// BLE central (watch) -> peripheral (XIAO nRF52840).
// Only one GATT operation is in flight at a time.
class CollarBle extends Ble.BleDelegate {
    var _serviceUuid;
    var _commandUuid;
    var _batteryUuid;

    var _started = false;
    var _stopped = false;
    var _profileReady = false;
    var _scanOn = false;
    var _connecting = false;
    var _device = null;
    var _commandChar = null;
    var _batteryChar = null;
    var _ready = false;

    var _busy = false;
    var _busyOp = 0;       // 1=CCCD, 2=command, 3=battery read
    var _commands = [];
    var _enableNotify = false;
    var _needBatteryRead = false;
    var _lastBatteryRead = 0;
    var _nextRetry = 0;
    var _gattStart = 0;

    var state = "STARTING";
    // The user-visible intensity is a 1-10 level, not the raw PWM command byte.
    var intensity = CollarConfig.INITIAL_LEVEL;
    var battery = null;  // null = unknown
    var lastAction = "READY";

    function initialize() {
        Ble.BleDelegate.initialize();
        _serviceUuid = Ble.stringToUuid(CollarConfig.SERVICE_UUID);
        _commandUuid = Ble.stringToUuid(CollarConfig.COMMAND_UUID);
        _batteryUuid = Ble.stringToUuid(CollarConfig.BATTERY_UUID);
    }

    function start() {
        if (_started || _stopped) { return; }
        _started = true;
        try {
            // Initializes after first view render, not during app creation.
            Ble.setDelegate(self);
            Ble.setConnectionStrategy(Ble.CONNECTION_STRATEGY_SECURE_PAIR_BOND);
            Ble.registerProfile({
                :uuid => _serviceUuid,
                :characteristics => [
                    { :uuid => _commandUuid },
                    { :uuid => _batteryUuid,
                      :descriptors => [Ble.cccdUuid()] }
                ]
            });
            state = "REGISTERING";
        } catch (e) {
            state = "BLE ERROR";
            System.println("BLE start failed: " + e.getErrorMessage());
        }
        refresh();
    }

    function shutdown() {
        _stopped = true;
        _commands = []; // NEVER save or replay actuation commands.
        try {
            if (_scanOn) { Ble.setScanState(Ble.SCAN_STATE_OFF); }
            Ble.setDelegate(null);
        } catch (e) {
            System.println("BLE shutdown: " + e.getErrorMessage());
        }
    }

    function refresh() {
        WatchUi.requestUpdate();
    }

    function isReady() {
        return _ready && _device != null;
    }

    // Called every second by the foreground view's Timer.
    function tick() {
        if (_stopped || !_started) { return; }
        var now = System.getTimer();

        if (state == "DISCOVERING") {
            discoverGatt();
            if (!_ready && now - _gattStart > 12000) {
                state = "GATT MISSING";
                refresh();
            }
        }
        if (_ready && _batteryChar != null &&
            now - _lastBatteryRead >= 60000) {
            _needBatteryRead = true;
            _lastBatteryRead = now;
            pump();
        }
        if (_profileReady && !_scanOn && !_connecting &&
            _device == null && now >= _nextRetry) {
            startScan();
        }
    }

    function startScan() {
        if (!_profileReady || _stopped || _connecting || _device != null) {
            return;
        }
        try {
            state = "SEARCHING";
            _scanOn = true;
            Ble.setScanState(Ble.SCAN_STATE_SCANNING);
        } catch (e) {
            _scanOn = false;
            state = "SCAN ERROR";
            _nextRetry = System.getTimer() + 5000;
        }
        refresh();
    }

    function onProfileRegister(uuid, status) {
        if (_stopped) { return; }
        if (status == Ble.STATUS_SUCCESS) {
            _profileReady = true;
            _nextRetry = 0;
            startScan();
        } else {
            state = "PROFILE ERROR";
            refresh();
        }
    }

    function onScanResults(results) {
        if (_stopped || _connecting || _device != null) { return; }
        var item = results.next();
        while (item != null) {
            var uuids = item.getServiceUuids();
            var advertised = uuids.next();
            while (advertised != null) {
                if (advertised.equals(_serviceUuid)) {
                    connectFound(item);
                    return;
                }
                advertised = uuids.next();
            }
            item = results.next();
        }
    }

    function connectFound(result) {
        _connecting = true;
        _scanOn = false;
        state = "PAIRING";
        refresh();
        try {
            Ble.setScanState(Ble.SCAN_STATE_OFF);
            _device = Ble.pairDevice(result);
            if (_device == null) {
                _connecting = false;
                state = "RETRYING";
                _nextRetry = System.getTimer() + 3000;
            }
        } catch (e) {
            _device = null;
            _connecting = false;
            state = "PAIR ERROR";
            _nextRetry = System.getTimer() + 5000;
            System.println("pairDevice: " + e.getErrorMessage());
        }
        refresh();
    }

    function onScanStateChange(scanState, status) {
        _scanOn = (scanState == Ble.SCAN_STATE_SCANNING &&
                   status == Ble.STATUS_SUCCESS);
        if (status != Ble.STATUS_SUCCESS && !_connecting && _device == null) {
            state = "SCAN ERROR";
            _nextRetry = System.getTimer() + 5000;
            refresh();
        }
    }

    function onConnectedStateChanged(device, connectionState) {
        if (_stopped) { return; }
        if (connectionState == Ble.CONNECTION_STATE_CONNECTED) {
            _device = device;
            _connecting = false;
            _scanOn = false;
            _ready = false;
            state = "SECURING";
            refresh();

            // Do not actuate until the watch reports the bond succeeded.
            if (device.isBonded()) {
                beginDiscovery();
            }
        } else {
            dropConnection();
            state = (connectionState == Ble.CONNECTION_STATE_REJECTED)
                ? "SECURITY" : "RECONNECT";
            _nextRetry = System.getTimer() + 3000;
            refresh();
        }
    }

    function onEncryptionStatus(device, status) {
        if (_stopped || _device == null) { return; }
        if (status == Ble.STATUS_SUCCESS && device.isBonded()) {
            beginDiscovery();
        } else if (status != Ble.STATUS_SUCCESS) {
            state = "BOND ERROR";
            refresh();
        }
    }

    function beginDiscovery() {
        if (_ready || state == "DISCOVERING") { return; }
        state = "DISCOVERING";
        _gattStart = System.getTimer();
        discoverGatt();
        refresh();
    }

    function discoverGatt() {
        if (_device == null || _ready) { return; }
        try {
            var service = _device.getService(_serviceUuid);
            if (service == null) { return; }
            var cmd = service.getCharacteristic(_commandUuid);
            if (cmd == null) { return; }

            _commandChar = cmd;
            _batteryChar = service.getCharacteristic(_batteryUuid);
            _ready = true;
            state = "CONNECTED";
            _enableNotify = (_batteryChar != null);
            _needBatteryRead = (_batteryChar != null);
            _lastBatteryRead = System.getTimer();
            pump();
            refresh();
        } catch (e) {
            System.println("GATT discovery: " + e.getErrorMessage());
        }
    }

    function dropConnection() {
        _device = null;
        _commandChar = null;
        _batteryChar = null;
        _ready = false;
        _connecting = false;
        _scanOn = false;
        _busy = false;
        _busyOp = 0;
        _commands = [];
        _enableNotify = false;
        _needBatteryRead = false;
        battery = null;
        lastAction = "DISCONNECTED";
    }

    function increase() {
        intensity += 1;
        if (intensity > CollarConfig.MAX_LEVEL) {
            intensity = CollarConfig.MAX_LEVEL;
        }
        refresh();
    }

    function decrease() {
        intensity -= 1;
        if (intensity < CollarConfig.MIN_LEVEL) {
            intensity = CollarConfig.MIN_LEVEL;
        }
        refresh();
    }

    function shortVibrate() {
        sendCommand(1, CollarConfig.SHORT_UNITS, "SHORT VIB");
    }

    function longVibrate() {
        sendCommand(1, CollarConfig.LONG_UNITS, "LONG VIB");
    }

    function tone() {
        sendCommand(2, CollarConfig.TONE_UNITS, "TONE");
    }

    function sendCommand(mode, duration, label) {
        if (!isReady()) {
            lastAction = "NOT CONNECTED";
            refresh();
            return;
        }

        // 3 bytes: mode, scaled PWM intensity, duration in 100ms units.
        // Matches docs/GATT_PROFILE.md; minimum level 1 -> 75.
        var command = new [3]b;
        command[0] = mode;
        command[1] = CollarConfig.PWM_BASE + intensity * CollarConfig.PWM_STEP;
        command[2] = duration;

        // Limit the queue; never accumulate many actuator commands.
        if (_commands.size() >= 2) {
            lastAction = "COMMAND BUSY";
            refresh();
            return;
        }
        _commands.add(command);
        lastAction = label;
        pump();
        refresh();
    }

    function pump() {
        if (_busy || !_ready || _device == null) { return; }

        // Enable battery notifications first. A CCCD write is a GATT
        // transaction and must not overlap with a command/write/read.
        if (_enableNotify && _batteryChar != null) {
            _enableNotify = false;
            var cccd = _batteryChar.getDescriptor(Ble.cccdUuid());
            if (cccd != null) {
                try {
                    _busy = true;
                    _busyOp = 1;
                    cccd.requestWrite([0x01, 0x00]b);
                    return;
                } catch (e) {
                    _busy = false;
                    _busyOp = 0;
                    System.println("CCCD: " + e.getErrorMessage());
                }
            }
        }

        // User commands have priority over periodic battery telemetry.
        if (_commands.size() > 0) {
            var command = _commands[0];
            _commands = _commands.slice(1, null);
            try {
                _busy = true;
                _busyOp = 2;
                _commandChar.requestWrite(command, {
                    :writeType => Ble.WRITE_TYPE_WITH_RESPONSE
                });
                return;
            } catch (e) {
                _busy = false;
                _busyOp = 0;
                lastAction = "WRITE ERROR";
                System.println("Command write: " + e.getErrorMessage());
            }
        }

        if (_needBatteryRead && _batteryChar != null) {
            _needBatteryRead = false;
            try {
                _busy = true;
                _busyOp = 3;
                _batteryChar.requestRead();
                return;
            } catch (e) {
                _busy = false;
                _busyOp = 0;
                System.println("Battery read: " + e.getErrorMessage());
            }
        }
        refresh();
    }

    function onDescriptorWrite(descriptor, status) {
        if (_busyOp != 1) { return; }
        _busy = false;
        _busyOp = 0;
        if (status != Ble.STATUS_SUCCESS) {
            System.println("Battery notifications unavailable");
        }
        pump();
    }

    function onCharacteristicWrite(characteristic, status) {
        if (_busyOp != 2) { return; }
        _busy = false;
        _busyOp = 0;
        if (status != Ble.STATUS_SUCCESS) {
            lastAction = "WRITE FAILED";
        }
        pump();
        refresh();
    }

    function updateBattery(value) {
        if (value == null || value.size() < 1) { return; }
        var pct = value[0];
        if (pct >= 0 && pct <= 100) {
            battery = pct;
            refresh();
        }
    }

    function onCharacteristicRead(characteristic, status, value) {
        if (_busyOp != 3) { return; }
        _busy = false;
        _busyOp = 0;
        if (status == Ble.STATUS_SUCCESS &&
            characteristic.getUuid().equals(_batteryUuid)) {
            updateBattery(value);
        }
        pump();
    }

    function onCharacteristicChanged(characteristic, value) {
        if (characteristic.getUuid().equals(_batteryUuid)) {
            updateBattery(value);
        }
    }
}
