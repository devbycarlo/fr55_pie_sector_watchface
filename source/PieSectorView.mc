import Toybox.Application.Properties;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.WatchUi;

class PieSectorView extends WatchUi.WatchFace {
    // Cached settings
    private var _use24Hour as Boolean = false;
    private var _smoothHour as Boolean = false;
    private var _darkMode as Boolean = false;
    private var _tickLen as Number = 26;
    private var _tickWidth as Number = 2;

    // Precomputed FR55 geometry (208x208)
    private var _cx as Number = 104;
    private var _cy as Number = 104;
    private var _radius as Number = 102;

    function initialize() {
        WatchFace.initialize();
        loadSettings();
    }

    function loadSettings() as Void {
        var use24 = Properties.getValue("use24Hour");
        if (use24 instanceof Boolean) {
            _use24Hour = use24;
        }
        var smooth = Properties.getValue("smoothHour");
        if (smooth instanceof Boolean) {
            _smoothHour = smooth;
        }
        var dark = Properties.getValue("darkMode");
        if (dark instanceof Boolean) {
            _darkMode = dark;
        }
        var tLen = Properties.getValue("tickLength");
        if (tLen instanceof Number) {
            _tickLen = tLen;
        }
        var tWid = Properties.getValue("tickWidth");
        if (tWid instanceof Number) {
            _tickWidth = tWid;
        }
    }

    function onLayout(dc as Dc) as Void {
        _cx = dc.getWidth() / 2;
        _cy = dc.getHeight() / 2;
        _radius = (_cx < _cy ? _cx : _cy) - 2;
    }

    function onUpdate(dc as Dc) as Void {
        var bgColor = _darkMode ? Graphics.COLOR_BLACK : Graphics.COLOR_WHITE;
        var fgColor = _darkMode ? Graphics.COLOR_WHITE : Graphics.COLOR_BLACK;

        // Clear full 208x208 MIP canvas
        dc.setColor(bgColor, bgColor);
        dc.clear();

        var clock = System.getClockTime();
        var hour = clock.hour;
        var min = clock.min;

        // Calculate sector angle in degrees clockwise from 12 o'clock (0..360)
        var sectorDeg = 0.0;
        if (_use24Hour) {
            // 24H Mode: 15 deg per hour (12:00 = 180 deg, 18:00 = 270 deg)
            var hVal = _smoothHour ? (hour + (min / 60.0)) : hour.toFloat();
            sectorDeg = hVal * 15.0;
        } else {
            // 12H Mode: 30 deg per hour (3:00 = 90 deg, 5:00 = 150 deg)
            var h12 = hour % 12;
            var hVal = _smoothHour ? (h12 + (min / 60.0)) : h12.toFloat();
            sectorDeg = hVal * 30.0;
        }

        // Minute tick angle clockwise from 12 o'clock (0..360)
        var minDeg = min * 6.0;

        // Draw filled pie sector using lightweight triangle fan (no offscreen buffers)
        if (sectorDeg > 0.0) {
            drawPieSector(dc, _cx, _cy, _radius, sectorDeg, fgColor);
        }

        // Draw outer rim
        dc.setColor(fgColor, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(1);
        dc.drawCircle(_cx, _cy, _radius);

        // Determine if minute tick lies inside the filled sector for contrast inversion
        var insideSector = (minDeg <= sectorDeg);
        var tickColor = insideSector ? bgColor : fgColor;

        // Draw radial minute tick from perimeter inward
        var minRad = (minDeg - 90.0) * (Math.PI / 180.0);
        var xOuter = _cx + Math.round(_radius * Math.cos(minRad));
        var yOuter = _cy + Math.round(_radius * Math.sin(minRad));
        var xInner = _cx + Math.round((_radius - _tickLen) * Math.cos(minRad));
        var yInner = _cy + Math.round((_radius - _tickLen) * Math.sin(minRad));

        dc.setColor(tickColor, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(_tickWidth);
        dc.drawLine(xOuter, yOuter, xInner, yInner);
        dc.setPenWidth(1);
    }

    // Memory-efficient pie sector renderer for FR55 (208x208 MIP)
    private function drawPieSector(dc as Dc, cx as Number, cy as Number, r as Number, deg as Float, color as Number) as Void {
        dc.setColor(color, color);

        if (deg >= 359.5) {
            dc.fillCircle(cx, cy, r);
            return;
        }

        var stepDeg = 6.0;
        var steps = Math.ceil(deg / stepDeg).toNumber();
        if (steps < 1) {
            steps = 1;
        }

        var pts = new Array<Array<Number>>[steps + 2];
        pts[0] = [cx, cy];

        for (var i = 0; i <= steps; i++) {
            var aDeg = i * stepDeg;
            if (aDeg > deg) {
                aDeg = deg;
            }
            var rad = (aDeg - 90.0) * (Math.PI / 180.0);
            var px = cx + Math.round(r * Math.cos(rad));
            var py = cy + Math.round(r * Math.sin(rad));
            pts[i + 1] = [px, py];
        }

        dc.fillPolygon(pts);
    }
}
