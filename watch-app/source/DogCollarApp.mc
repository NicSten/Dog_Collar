import Toybox.Application;
import Toybox.WatchUi;

class DogCollarApp extends Application.AppBase {
    var _ble;

    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        _ble = new CollarBle();
        return [new CollarView(_ble), new CollarButtons(_ble)];
    }

    function onStop(state) {
        if (_ble != null) {
            _ble.shutdown();
        }
    }
}
