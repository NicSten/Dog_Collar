import Toybox.WatchUi;
import Toybox.Graphics;
import Toybox.Timer;

// Instinct 3 Solar: monochrome MIP, with top-right circular window.
class CollarView extends WatchUi.View {
    var _ble;
    var _heartbeat;
    var _begun = false;

    function initialize(ble) {
        View.initialize();
        _ble = ble;
        _heartbeat = new Timer.Timer();
    }

    function onShow() {
        _heartbeat.start(method(:onTick), 1000, true);
    }

    function onHide() {
        _heartbeat.stop();
    }

    function onTick() {
        if (!_begun) {
            _begun = true;
            _ble.start();
        }
        _ble.tick();
        WatchUi.requestUpdate();
    }

    function onUpdate(dc) {
        var w = dc.getWidth();
        var x = w / 2;
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_WHITE);
        dc.clear();

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.drawText(12, 8, Graphics.FONT_SMALL, "COLLAR",
            Graphics.TEXT_JUSTIFY_LEFT);
        dc.drawText(x, 45, Graphics.FONT_SMALL, _ble.state,
            Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(x, 72, Graphics.FONT_MEDIUM,
            "Level " + _ble.intensity.toString(),
            Graphics.TEXT_JUSTIFY_CENTER);

        var batt = "--";
        if (_ble.battery != null) {
            batt = _ble.battery.toString() + "%";
        }
        dc.drawText(x, 100, Graphics.FONT_SMALL, "Batt " + batt,
            Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(x, 122, Graphics.FONT_XTINY, _ble.lastAction,
            Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(x, 142, Graphics.FONT_XTINY,
            "GPS 1x SHORT  2x LONG", Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(x, 156, Graphics.FONT_XTINY,
            "UP/DN LEVEL  BACK TONE", Graphics.TEXT_JUSTIFY_CENTER);
    }
}
