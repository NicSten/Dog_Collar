import Toybox.Timer;
import Toybox.System;
import Toybox.WatchUi;

// Uses semantic button callbacks. Validate button mapping on physical watch.
class CollarButtons extends WatchUi.BehaviorDelegate {
    var _ble;
    var _tapTimer;
    var _waitingForSecond = false;
    var _lastBack = -10000;

    function initialize(ble) {
        BehaviorDelegate.initialize();
        _ble = ble;
        _tapTimer = new Timer.Timer();
    }

    function onSelect() {
        // Single GPS/START = short vibration; double = long vibration.
        if (_waitingForSecond) {
            _waitingForSecond = false;
            _tapTimer.stop();
            _ble.longVibrate();
        } else {
            _waitingForSecond = true;
            _tapTimer.start(method(:singleClickTimeout), 380, false);
        }
        return true;
    }

    function singleClickTimeout() {
        if (_waitingForSecond) {
            _waitingForSecond = false;
            _ble.shortVibrate();
        }
    }

    function onPreviousPage() {
        _ble.increase();
        return true;
    }

    function onNextPage() {
        _ble.decrease();
        return true;
    }

    function onBack() {
        // First BACK press = tone, second within 700ms exits the app.
        var now = System.getTimer();
        if (now - _lastBack < 700) {
            _lastBack = -10000;
            return false;
        }
        _lastBack = now;
        _ble.tone();
        return true;
    }
}
