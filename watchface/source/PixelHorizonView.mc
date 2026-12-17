import Toybox.ActivityMonitor;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;
import Toybox.Weather;

class PixelHorizonView extends WatchUi.WatchFace {

    private var _isSleeping as Boolean = false;

    private var _fTime134 as Graphics.FontType = Graphics.FONT_NUMBER_HOT;
    private var _fTime116 as Graphics.FontType = Graphics.FONT_NUMBER_HOT;
    private var _fSec28   as Graphics.FontType = Graphics.FONT_SMALL;
    private var _fUi28    as Graphics.FontType = Graphics.FONT_MEDIUM;
    private var _fUi24    as Graphics.FontType = Graphics.FONT_SMALL;
    private var _fUi20    as Graphics.FontType = Graphics.FONT_XTINY;

    private var _vArcTop as Graphics.VectorFont or Null = null;
    private var _vArcBot as Graphics.VectorFont or Null = null;

    // 4-tier luminance hierarchy on pure AMOLED #000000
    private const COL_BG         = 0x000000;
    private const COL_WHITE      = 0xFFFFFF;
    private const COL_BRIGHT_TXT = 0xE9ECF2;
    private const COL_SILVER     = 0xD8DEE9;
    private const COL_SEC        = 0xA6AEBC;
    private const COL_ARC_BOT    = 0x9BA3B2;
    private const COL_MUTED      = 0x8C94A3;
    private const COL_DAY_DOT    = 0xE6ECF5;
    private const COL_NIGHT_DOT  = 0x485060;
    private const COL_EDGE_ARC   = 0x282E3A;
    private const COL_TICK_MAJOR = 0x444B59;
    private const COL_TICK_MINOR = 0x22262F;
    private const COL_DIVIDER_H  = 0x2B303B;
    private const COL_DIVIDER_V  = 0x22262F;
    private const COL_AOD_TIME   = 0x5E646F;
    private const COL_AOD_SUB    = 0x3A3F49;

    // 9x7 Borderless Pure Electronic Pixel Weather Sprites
    // 0 = off, 1 = crisp white dot, 2 = single accent dot
    private const SPRITE_SUNNY as Array<String> = [
        "000020000",
        "010000010",
        "000121000",
        "201222102",
        "000121000",
        "010000010",
        "000020000"
    ];

    private const SPRITE_CLOUDY as Array<String> = [
        "000002000",
        "000022200",
        "001102000",
        "011111000",
        "111111110",
        "111111111",
        "011111110"
    ];

    private const SPRITE_OVERCAST as Array<String> = [
        "000000000",
        "000111000",
        "001111100",
        "011111110",
        "111111111",
        "011111110",
        "000000000"
    ];

    private const SPRITE_RAIN as Array<String> = [
        "001111000",
        "011111100",
        "111111110",
        "011111100",
        "000000000",
        "002020200",
        "020202000"
    ];

    private const SPRITE_STORM as Array<String> = [
        "001111000",
        "011111100",
        "111111110",
        "000022000",
        "000220000",
        "000022000",
        "000200000"
    ];

    private const SPRITE_SNOW as Array<String> = [
        "001111000",
        "011111100",
        "111111110",
        "000000000",
        "002000200",
        "000020000",
        "002000200"
    ];

    private const SPRITE_FOG as Array<String> = [
        "000000000",
        "011111110",
        "000000000",
        "111121111",
        "000000000",
        "011111110",
        "000000000"
    ];

    private const SPRITE_NIGHT as Array<String> = [
        "000111000",
        "001100020",
        "011000000",
        "011000000",
        "011000100",
        "001100000",
        "000111100"
    ];

    private const WEEKDAYS as Array<String> = [
        "周日", "周一", "周二", "周三", "周四", "周五", "周六"
    ];

    function initialize() {
        WatchFace.initialize();
    }

    function onLayout(dc as Dc) as Void {
        _fTime134 = WatchUi.loadResource(Rez.Fonts.Time134) as WatchUi.FontResource;
        _fTime116 = WatchUi.loadResource(Rez.Fonts.Time116) as WatchUi.FontResource;
        _fSec28   = WatchUi.loadResource(Rez.Fonts.Sec28) as WatchUi.FontResource;
        _fUi28    = WatchUi.loadResource(Rez.Fonts.Ui28) as WatchUi.FontResource;
        _fUi24    = WatchUi.loadResource(Rez.Fonts.Ui24) as WatchUi.FontResource;
        _fUi20    = WatchUi.loadResource(Rez.Fonts.Ui20) as WatchUi.FontResource;

        if (Graphics has :getVectorFont) {
            _vArcTop = Graphics.getVectorFont({
                :face => ["NotoSansSCMedium", "RobotoMedium"] as Array<String>,
                :size => 36
            });
            _vArcBot = Graphics.getVectorFont({
                :face => ["NotoSansSCMedium", "RobotoMedium"] as Array<String>,
                :size => 25
            });
        }
    }

    function onEnterSleep() as Void {
        _isSleeping = true;
        WatchUi.requestUpdate();
    }

    function onExitSleep() as Void {
        _isSleeping = false;
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }

        // Pure AMOLED black clear
        dc.setColor(COL_BG, COL_BG);
        dc.clear();

        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;
        var cy = h / 2;

        var style = PixelHorizonConfig.getStyle(); // 0=河石贴边, 1=同心秒轨, 2=48点阵环, 3=极昼双轨
        var colorMode = PixelHorizonConfig.getColorMode();
        var accent = PixelHorizonConfig.getAccentHex(colorMode);

        var now = Time.now();
        var info = Gregorian.info(now, Time.FORMAT_SHORT);
        var clock = System.getClockTime();

        var hour = clock.hour;
        var min  = clock.min;
        var sec  = clock.sec;
        var curH = hour.toFloat() + (min.toFloat() / 60.0);

        var sunData = fetchSunHours(now);
        var riseH = sunData[0] as Float;
        var setH  = sunData[1] as Float;
        var isDaytime = (curH >= riseH && curH <= setH);

        var weatherInfo = fetchWeather(isDaytime);
        var weatherSprite = weatherInfo[0] as Array<String>;
        var weatherLabel  = weatherInfo[1] as String;
        var tempStr       = weatherInfo[2] as String;

        var monthNum = info.month as Number;
        var dayNum   = info.day as Number;
        var dowIdx   = ((info.day_of_week as Number) - 1) % 7;
        if (dowIdx < 0) { dowIdx = 0; }
        var wkStr = WEEKDAYS[dowIdx];

        if (_isSleeping) {
            drawAOD(dc, cx, cy, hour, min, monthNum, dayNum, wkStr, style);
            return;
        }

        var steps = 0;
        var actInfo = ActivityMonitor.getInfo();
        if (actInfo != null) {
            var s = actInfo.steps;
            if (s != null) {
                steps = s;
            }
        }
        var bat = System.getSystemStats().battery.toNumber();

        if (style == 0) {
            drawStylePebbleArc(dc, cx, cy, hour, min, sec, monthNum, dayNum, wkStr, weatherLabel, tempStr, steps, bat, accent);
            return;
        }

        if (style == 1) {
            drawStyleConcentricTrack(dc, cx, cy, hour, min, sec, monthNum, dayNum, wkStr, weatherSprite, weatherLabel, tempStr, steps, bat, accent, colorMode);
            return;
        }

        if (style == 2) {
            drawStyleDotRing48(dc, cx, cy, curH, riseH, setH, hour, min, sec, monthNum, dayNum, wkStr, weatherSprite, weatherLabel, tempStr, steps, bat, accent);
            return;
        }

        drawStyleDaylightSplit(dc, cx, cy, hour, min, sec, monthNum, dayNum, wkStr, weatherSprite, weatherLabel, tempStr, steps, bat, accent);
    }

    // Style 1: 河石贴边 (Full active-edge radial arcs + true-edge left/right brackets)
    private function drawStylePebbleArc(
        dc as Dc,
        cx as Number,
        cy as Number,
        hour as Number,
        min as Number,
        sec as Number,
        monthNum as Number,
        dayNum as Number,
        wkStr as String,
        weatherLabel as String,
        tempStr as String,
        steps as Number,
        bat as Number,
        accent as Number
    ) as Void {
        var leftTop = monthNum.format("%d") + "月" + dayNum.format("%d") + "日 " + wkStr;
        var rightTop = weatherLabel + " " + tempStr;
        var botStr = "电量 " + bat.format("%d") + "% · " + formatSteps(steps) + " 步";

        // Subtle left/right true-edge anchor brackets trimmed cleanly below enlarged top arc
        dc.setColor(COL_EDGE_ARC, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawArc(cx, cy, 223, Graphics.ARC_COUNTER_CLOCKWISE, 164, 196);
        dc.drawArc(cx, cy, 223, Graphics.ARC_COUNTER_CLOCKWISE, 344, 16);

        var vTop = _vArcTop;
        if (vTop != null && (dc has :drawRadialText)) {
            var lw = dc.getTextWidthInPixels(leftTop, vTop).toFloat();
            var rw = dc.getTextWidthInPixels(rightTop, vTop).toFloat();
            var arcR = 195.0;
            var degPerPx = 180.0 / (Math.PI * arcR);
            var gapDeg = 5.5;
            var dotAngle = 90.0 - (((lw - rw) / 2.0) * degPerPx);
            var leftEndAngle = dotAngle + gapDeg;
            var rightStartAngle = dotAngle - gapDeg;

            dc.setColor(COL_SILVER, Graphics.COLOR_TRANSPARENT);
            dc.drawRadialText(
                cx, cy, vTop, leftTop,
                Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER,
                leftEndAngle, 195, Graphics.RADIAL_TEXT_DIRECTION_CLOCKWISE
            );
            drawRingDot(dc, cx, cy, 195, dotAngle, 4, COL_SILVER);
            dc.setColor(accent, Graphics.COLOR_TRANSPARENT);
            dc.drawRadialText(
                cx, cy, vTop, rightTop,
                Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER,
                rightStartAngle, 195, Graphics.RADIAL_TEXT_DIRECTION_CLOCKWISE
            );
        } else {
            dc.setColor(COL_SILVER, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, 72, _fUi28, leftTop + " · " + rightTop, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        }

        drawTabularTime(dc, cx, cy - 4, _fTime134, hour, min, 6, 20, COL_WHITE);

        // Optically centered [accent dot + tabular ss] beneath colon
        var secY = cy + 92;
        dc.setColor(accent, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx - 22, secY, 4);
        dc.setColor(COL_SEC, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx + 8, secY, _fSec28, sec.format("%02d"), Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        var botColor = (bat <= 20) ? accent : COL_ARC_BOT;
        var vBot = _vArcBot;
        if (vBot != null && (dc has :drawRadialText)) {
            dc.setColor(botColor, Graphics.COLOR_TRANSPARENT);
            dc.drawRadialText(
                cx, cy, vBot, botStr,
                Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER,
                270, 208, Graphics.RADIAL_TEXT_DIRECTION_COUNTER_CLOCKWISE
            );
        } else {
            dc.setColor(botColor, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, 384, _fUi20, botStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        }
    }

    // Style 2: 同心秒轨 (Full 224px perimeter ticks + 12s comet trail + Concentric seconds frame)
    private function drawStyleConcentricTrack(
        dc as Dc,
        cx as Number,
        cy as Number,
        hour as Number,
        min as Number,
        sec as Number,
        monthNum as Number,
        dayNum as Number,
        wkStr as String,
        weatherSprite as Array<String>,
        weatherLabel as String,
        tempStr as String,
        steps as Number,
        bat as Number,
        accent as Number,
        colorMode as Number
    ) as Void {
        var rOuter = 224.0;
        for (var i = 0; i < 60; i++) {
            var rad = (90.0 - i.toFloat() * 6.0) * Math.PI / 180.0;
            var cosA = Math.cos(rad);
            var sinA = Math.sin(rad);
            var diff = (sec - i + 60) % 60;
            var rInner = 218.0;

            if (i == sec) {
                rInner = 205.0;
                dc.setPenWidth(3);
                dc.setColor(accent, Graphics.COLOR_TRANSPARENT);
            } else if (diff >= 1 && diff <= 12) {
                rInner = 215.0;
                dc.setPenWidth(2);
                dc.setColor(PixelHorizonConfig.getAccentTrailHex(colorMode, diff), Graphics.COLOR_TRANSPARENT);
            } else if (i % 5 == 0) {
                rInner = 213.0;
                dc.setPenWidth(2);
                dc.setColor(COL_TICK_MAJOR, Graphics.COLOR_TRANSPARENT);
            } else {
                dc.setPenWidth(1);
                dc.setColor(COL_TICK_MINOR, Graphics.COLOR_TRANSPARENT);
            }

            var x1 = cx + (cosA * rInner).toNumber();
            var y1 = cy - (sinA * rInner).toNumber();
            var x2 = cx + (cosA * rOuter).toNumber();
            var y2 = cy - (sinA * rOuter).toNumber();
            dc.drawLine(x1, y1, x2, y2);
        }

        // Top two-line glasses-free weather + date (left icon, right large weather/temp & date/weekday)
        drawMiniPixelSprite(dc, weatherSprite, cx - 86, 82, 5, accent, 2);
        dc.setColor(COL_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            cx - 44,
            86,
            _fUi28,
            weatherLabel + " " + tempStr,
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER
        );
        dc.setColor(COL_SILVER, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            cx - 44,
            120,
            _fUi24,
            monthNum.format("%d") + "月" + dayNum.format("%d") + "日 " + wkStr,
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER
        );

        // Optically balanced [116px HH:MM + 10px gap + 50x48px seconds window]
        var twoDigitW = dc.getTextWidthInPixels("00", _fTime116);
        var timeTotalW = (twoDigitW * 2) + 20;
        var boxW = 50;
        var boxH = 48;
        var gap = 10;
        var unitW = timeTotalW + gap + boxW;
        var unitLeft = cx - (unitW / 2) + 3;
        var colonX = unitLeft + twoDigitW + 10;

        drawTabularTime(dc, colonX, cy, _fTime116, hour, min, 5, 17, COL_WHITE);

        var boxX = unitLeft + timeTotalW + gap;
        var boxY = cy - (boxH / 2);
        dc.setPenWidth(2);
        dc.setColor(accent, Graphics.COLOR_TRANSPARENT);
        dc.drawRoundedRectangle(boxX, boxY, boxW, boxH, 10);

        dc.setColor(COL_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(boxX + (boxW / 2), cy, _fSec28, sec.format("%02d"), Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Bottom calm telemetry
        dc.setColor((bat <= 20) ? accent : COL_MUTED, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            cx,
            350,
            _fUi20,
            "电量 " + bat.format("%d") + "% · " + formatSteps(steps) + " 步",
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
        );
    }

    // CIQ Arc Angle Mapping: 0°=3 o'clock, 90°=12 o'clock, 180°=9 o'clock, 270°=6 o'clock (CCW)
    // 24h clock: 00:00=270° (bottom), 06:00=180° (left), 12:00=90° (top), 18:00=0° (right), moving CLOCKWISE
    private function hourToCiqDeg(h as Float) as Float {
        var d = 270.0 - (h / 24.0) * 360.0;
        while (d < 0.0) { d += 360.0; }
        while (d >= 360.0) { d -= 360.0; }
        return d;
    }

    private function drawRingDot(
        dc as Dc,
        cx as Number,
        cy as Number,
        r as Number,
        ciqDeg as Float,
        dotR as Number,
        color as Number
    ) as Void {
        var rad = ciqDeg * Math.PI / 180.0;
        var px = cx + (Math.cos(rad) * r).toNumber();
        var py = cy - (Math.sin(rad) * r).toNumber();
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(px, py, dotR);
    }

    // Style 3: 48 点阵环 (48-dot 24h ring at r=220 + top split weather/date + 134px tabular time)
    private function drawStyleDotRing48(
        dc as Dc,
        cx as Number,
        cy as Number,
        curH as Float,
        riseH as Float,
        setH as Float,
        hour as Number,
        min as Number,
        sec as Number,
        monthNum as Number,
        dayNum as Number,
        wkStr as String,
        weatherSprite as Array<String>,
        weatherLabel as String,
        tempStr as String,
        steps as Number,
        bat as Number,
        accent as Number
    ) as Void {
        var ringR = 220;
        var curSlot = (curH * 2.0).toNumber() % 48;
        for (var i = 0; i < 48; i++) {
            var hVal = i.toFloat() * 0.5;
            var deg = hourToCiqDeg(hVal);
            if (i == curSlot) {
                drawRingDot(dc, cx, cy, ringR, deg, 6, accent);
            } else if (hVal >= riseH && hVal <= setH) {
                drawRingDot(dc, cx, cy, ringR, deg, 3, COL_DAY_DOT);
            } else {
                drawRingDot(dc, cx, cy, ringR, deg, 2, COL_NIGHT_DOT);
            }
        }

        // Top left-sprite + right-text weather & date
        drawMiniPixelSprite(dc, weatherSprite, cx - 72, 92, 4, accent, 2);
        dc.setColor(COL_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            cx - 30,
            92,
            _fUi24,
            weatherLabel + " " + tempStr,
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER
        );
        dc.setColor(COL_SEC, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            cx - 30,
            122,
            _fUi20,
            monthNum.format("%d") + "月" + dayNum.format("%d") + "日 " + wkStr,
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER
        );

        // Hero centered tabular time
        drawTabularTime(dc, cx, 224, _fTime134, hour, min, 6, 20, COL_WHITE);

        // Centered quiet seconds
        dc.setColor(accent, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx - 22, 304, 4);
        dc.setColor(COL_SEC, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx + 8, 304, _fSec28, sec.format("%02d"), Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Bottom calm telemetry
        dc.setColor((bat <= 20) ? accent : COL_MUTED, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            cx,
            354,
            _fUi20,
            "电量 " + bat.format("%d") + "% · " + formatSteps(steps) + " 步",
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
        );
    }

    // Style 4: 极昼双轨 (Expanded 62/38 split sharing single central axis cx=227)
    private function drawStyleDaylightSplit(
        dc as Dc,
        cx as Number,
        cy as Number,
        hour as Number,
        min as Number,
        sec as Number,
        monthNum as Number,
        dayNum as Number,
        wkStr as String,
        weatherSprite as Array<String>,
        weatherLabel as String,
        tempStr as String,
        steps as Number,
        bat as Number,
        accent as Number
    ) as Void {
        var dateTxt = wkStr + " · " + monthNum.format("%d") + "月" + dayNum.format("%d") + "日";
        var dw = dc.getTextWidthInPixels(dateTxt, _fUi24);
        var dsx = cx - ((16 + dw) / 2);

        dc.setColor(accent, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(dsx + 4, 76, 4);
        dc.setColor(COL_SILVER, Graphics.COLOR_TRANSPARENT);
        dc.drawText(dsx + 16, 76, _fUi24, dateTxt, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);

        drawTabularTime(dc, cx, 182, _fTime134, hour, min, 6, 20, COL_WHITE);

        // Centered quiet seconds above horizontal split
        dc.setColor(accent, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx - 22, 256, 4);
        dc.setColor(COL_SEC, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx + 8, 256, _fSec28, sec.format("%02d"), Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Golden 62/38 horizontal hairline + central vertical divider
        dc.setPenWidth(1);
        dc.setColor(COL_DIVIDER_H, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(40, 284, 414, 284);
        dc.setColor(COL_DIVIDER_V, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(cx, 300, cx, 388);

        // Lower-left: Weather hold zone
        drawMiniPixelSprite(dc, weatherSprite, 142, 306, 4, accent, 2);
        dc.setColor(COL_BRIGHT_TXT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(142, 362, _fUi24, weatherLabel + " " + tempStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Lower-right: Battery & Steps hold zone
        dc.setColor((bat <= 20) ? accent : COL_MUTED, Graphics.COLOR_TRANSPARENT);
        dc.drawText(312, 322, _fUi20, "电量 " + bat.format("%d") + "%", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(COL_SILVER, Graphics.COLOR_TRANSPARENT);
        dc.drawText(312, 362, _fUi24, formatSteps(steps) + " 步", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // Strict tabular digit time + tight optical vector circular colon
    private function drawTabularTime(
        dc as Dc,
        colonX as Number,
        cy as Number,
        font as Graphics.FontType,
        hour as Number,
        min as Number,
        dotR as Number,
        halfGap as Number,
        color as Number
    ) as Void {
        var hStr = hour.format("%02d");
        var mStr = min.format("%02d");
        var gap = (font == _fTime116) ? 10 : 12;

        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(colonX - gap, cy, font, hStr, Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.fillCircle(colonX, cy - 3 - halfGap, dotR);
        dc.fillCircle(colonX, cy - 3 + halfGap, dotR);
        dc.drawText(colonX + gap, cy, font, mStr, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    private function drawMiniPixelSprite(
        dc as Dc,
        sprite as Array<String>,
        centerX as Number,
        topY as Number,
        pitch as Number,
        accent as Number,
        dotR as Number
    ) as Void {
        var rows = sprite.size();
        var cols = 9;
        var ox = centerX - (((cols - 1) * pitch) / 2);

        for (var r = 0; r < rows; r++) {
            var line = sprite[r];
            for (var c = 0; c < cols; c++) {
                var ch = line.substring(c, c + 1);
                if (ch == null || ch.equals("0")) {
                    continue;
                }
                var px = ox + (c * pitch);
                var py = topY + (r * pitch);
                if (ch.equals("2")) {
                    dc.setColor(accent, Graphics.COLOR_TRANSPARENT);
                } else {
                    dc.setColor(COL_WHITE, Graphics.COLOR_TRANSPARENT);
                }
                dc.fillCircle(px, py, dotR);
            }
        }
    }

    // Burn-in safe low-OPR (<5%) AMOLED AOD with per-minute pixel shift
    private function drawAOD(
        dc as Dc,
        cx as Number,
        cy as Number,
        hour as Number,
        min as Number,
        monthNum as Number,
        dayNum as Number,
        wkStr as String,
        style as Number
    ) as Void {
        var sx = ((min % 3) - 1) * 2;
        var sy = (((min / 3) % 3) - 1) * 2;
        var ax = cx + sx;
        var ay = cy + sy;

        var timeY = (style == 3) ? (ay - 18) : ay;
        drawTabularTime(dc, ax, timeY, _fTime116, hour, min, 4, 16, COL_AOD_TIME);

        if (style != 1) {
            var subY = (style == 3) ? (ay + 58) : (ay + 88);
            var subTxt = wkStr + " · " + monthNum.format("%d") + "月" + dayNum.format("%d") + "日";
            dc.setColor(COL_AOD_SUB, Graphics.COLOR_TRANSPARENT);
            dc.drawText(ax, subY, _fUi20, subTxt, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        }
    }

    private function formatSteps(steps as Number) as String {
        if (steps >= 1000) {
            var th = steps / 1000;
            var rem = steps % 1000;
            return th.format("%d") + "," + rem.format("%03d");
        }
        return steps.format("%d");
    }

    // Returns [riseHourFloat, setHourFloat]
    private function fetchSunHours(now as Time.Moment) as Array<Float> {
        var riseH = 6.5;
        var setH  = 17.5;

        if (Toybox has :Weather) {
            var cond = Weather.getCurrentConditions();
            if (cond != null) {
                var loc = cond.observationLocationPosition;
                if (loc != null) {
                    var riseM = Weather.getSunrise(loc, now);
                    var setM  = Weather.getSunset(loc, now);
                    if (riseM != null) {
                        var ri = Gregorian.info(riseM, Time.FORMAT_SHORT);
                        riseH = ri.hour.toFloat() + ri.min.toFloat() / 60.0;
                    }
                    if (setM != null) {
                        var si = Gregorian.info(setM, Time.FORMAT_SHORT);
                        setH = si.hour.toFloat() + si.min.toFloat() / 60.0;
                    }
                }
            }
        }
        return [ riseH, setH ];
    }

    // Returns [spriteArray, chineseLabel, tempString]
    private function fetchWeather(isDaytime as Boolean) as Array {
        var sprite = isDaytime ? SPRITE_CLOUDY : SPRITE_NIGHT;
        var label  = isDaytime ? "多云" : "晴夜";
        var tempStr = "--°";

        if (Toybox has :Weather) {
            var cond = Weather.getCurrentConditions();
            if (cond != null) {
                var temp = cond.temperature;
                if (temp != null) {
                    tempStr = temp.format("%d") + "°";
                }
                if (cond.condition != null) {
                    var c = cond.condition;
                    if (c == Weather.CONDITION_CLEAR || c == Weather.CONDITION_FAIR || c == Weather.CONDITION_MOSTLY_CLEAR) {
                        sprite = isDaytime ? SPRITE_SUNNY : SPRITE_NIGHT;
                        label  = isDaytime ? "晴" : "晴夜";
                    } else if (c == Weather.CONDITION_PARTLY_CLOUDY || c == Weather.CONDITION_PARTLY_CLEAR || c == Weather.CONDITION_THIN_CLOUDS) {
                        sprite = isDaytime ? SPRITE_CLOUDY : SPRITE_NIGHT;
                        label  = "多云";
                    } else if (c == Weather.CONDITION_MOSTLY_CLOUDY || c == Weather.CONDITION_CLOUDY) {
                        sprite = SPRITE_OVERCAST;
                        label  = "阴";
                    } else if (c == Weather.CONDITION_THUNDERSTORMS || c == Weather.CONDITION_SCATTERED_THUNDERSTORMS || c == Weather.CONDITION_CHANCE_OF_THUNDERSTORMS) {
                        sprite = SPRITE_STORM;
                        label  = "雷雨";
                    } else if (c == Weather.CONDITION_LIGHT_RAIN || c == Weather.CONDITION_DRIZZLE || c == Weather.CONDITION_LIGHT_SHOWERS || c == Weather.CONDITION_CHANCE_OF_SHOWERS) {
                        sprite = SPRITE_RAIN;
                        label  = "小雨";
                    } else if (c == Weather.CONDITION_RAIN || c == Weather.CONDITION_HEAVY_RAIN || c == Weather.CONDITION_SHOWERS || c == Weather.CONDITION_HEAVY_SHOWERS || c == Weather.CONDITION_SCATTERED_SHOWERS || c == Weather.CONDITION_RAIN_SNOW || c == Weather.CONDITION_SLEET) {
                        sprite = SPRITE_RAIN;
                        label  = "大雨";
                    } else if (c == Weather.CONDITION_SNOW || c == Weather.CONDITION_LIGHT_SNOW || c == Weather.CONDITION_HEAVY_SNOW || c == Weather.CONDITION_FLURRIES || c == Weather.CONDITION_CHANCE_OF_SNOW) {
                        sprite = SPRITE_SNOW;
                        label  = "雪";
                    } else if (c == Weather.CONDITION_FOG || c == Weather.CONDITION_MIST) {
                        sprite = SPRITE_FOG;
                        label  = "雾";
                    } else if (c == Weather.CONDITION_HAZE || c == Weather.CONDITION_DUST || c == Weather.CONDITION_SMOKE || c == Weather.CONDITION_SAND) {
                        sprite = SPRITE_FOG;
                        label  = "霾";
                    } else if (c == Weather.CONDITION_WINDY || c == Weather.CONDITION_SQUALL) {
                        sprite = SPRITE_CLOUDY;
                        label  = "大风";
                    }
                }
            }
        }
        return [ sprite, label, tempStr ];
    }
}
