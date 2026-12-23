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
    private const COL_BG          = 0x000000;
    private const COL_WHITE       = 0xFFFFFF;
    private const COL_BRIGHT_TXT  = 0xE9ECF2;
    private const COL_DAY_ARC     = 0xEEF2F8;
    private const COL_BAT_ARC     = 0x8F9BB0;
    private const COL_BAT_TRACK   = 0x353D4B;
    private const COL_SILVER      = 0xD8DEE9;
    private const COL_SEC         = 0xA6AEBC;
    private const COL_ARC_BOT     = 0x9BA3B2;
    private const COL_MUTED       = 0x8C94A3;
    private const COL_EDGE_ARC    = 0x282E3A;
    private const COL_DIVIDER_H   = 0x2B303B;
    private const COL_DIVIDER_V   = 0x22262F;
    private const COL_CARDINAL    = 0x626C7E;
    private const COL_TICK_MAJOR  = 0xAAB4C6;
    private const COL_TICK_MINOR  = 0x5E687A;
    private const COL_DOT_MAJOR   = 0x9FA9BC;
    private const COL_DOT_BASE    = 0x586274;
    private const COL_LED_ELAPSED = 0xC2CAD8;
    private const COL_LED_UNLIT   = 0x3E4656;
    private const COL_AOD_TIME    = 0x5E646F;
    private const COL_AOD_SUB     = 0x3A3F49;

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

    // 7x7 Orbiting Sky-Dome Pixel Sun & Crescent Moon for Style 1 (居中光环 · 日月巡天)
    private const MINI_SUN_7X7 as Array<String> = [
        "0002000",
        "0100010",
        "0022200",
        "2022202",
        "0022200",
        "0100010",
        "0002000"
    ];

    private const MINI_MOON_7X7 as Array<String> = [
        "0011100",
        "0110002",
        "1100000",
        "1100000",
        "1100010",
        "0110000",
        "0011100"
    ];

    // Custom 5x7 Hardware LED Dot-Matrix Digits (0-9) for Style 4 (全点阵 LED)
    private const MATRIX_DIGITS as Array<Array<String>> = [
        ["01110", "10001", "10011", "10101", "11001", "10001", "01110"],
        ["00100", "01100", "00100", "00100", "00100", "00100", "01110"],
        ["01110", "10001", "00001", "00110", "01000", "10000", "11111"],
        ["01110", "10001", "00001", "00110", "00001", "10001", "01110"],
        ["00010", "00110", "01010", "10010", "11111", "00010", "00010"],
        ["11111", "10000", "11110", "00001", "00001", "10001", "01110"],
        ["01110", "10000", "11110", "10001", "10001", "10001", "01110"],
        ["11111", "00001", "00010", "00100", "01000", "01000", "01000"],
        ["01110", "10001", "10001", "01110", "10001", "10001", "01110"],
        ["01110", "10001", "10001", "01111", "00001", "00001", "01110"]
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

        var style = PixelHorizonConfig.getStyle(); // 0=居中光环, 1=同心秒轨, 2=60点阵秒环, 3=全点阵LED, 4=纯白秒环, 5=纯白电量条, 6=河石贴边, 7=极昼双轨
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
            drawAOD(dc, cx, cy, hour, min, monthNum, dayNum, wkStr, style, colorMode);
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
            var showHaloIcon = (PixelHorizonConfig.getHaloWeatherIcon() == 1);
            drawStyleCenteredHalo(dc, cx, cy, curH, riseH, setH, isDaytime, hour, min, sec, monthNum, dayNum, wkStr, weatherSprite, weatherLabel, tempStr, steps, bat, accent, showHaloIcon);
            return;
        }

        if (style == 1) {
            drawStyleConcentricTrack(dc, cx, cy, hour, min, sec, monthNum, dayNum, wkStr, weatherSprite, weatherLabel, tempStr, steps, bat, accent, colorMode);
            return;
        }

        if (style == 2) {
            drawStyleDotRing60(dc, cx, cy, hour, min, sec, monthNum, dayNum, wkStr, weatherSprite, weatherLabel, tempStr, steps, bat, accent, colorMode);
            return;
        }

        if (style == 3) {
            drawStyleGiantMatrix(dc, cx, cy, hour, min, sec, monthNum, dayNum, wkStr, weatherSprite, weatherLabel, tempStr, steps, bat, accent);
            return;
        }

        if (style == 4) {
            drawStyleWhiteRingSeconds(dc, cx, cy, hour, min, sec, monthNum, dayNum, wkStr, weatherSprite, weatherLabel, tempStr, steps, bat, accent);
            return;
        }

        if (style == 5) {
            drawStyleWhiteRingBar(dc, cx, cy, hour, min, sec, monthNum, dayNum, wkStr, weatherSprite, weatherLabel, tempStr, steps, bat, accent);
            return;
        }

        if (style == 6) {
            drawStylePebbleArc(dc, cx, cy, hour, min, sec, monthNum, dayNum, wkStr, weatherLabel, tempStr, steps, bat, accent);
            return;
        }

        drawStyleDaylightSplit(dc, cx, cy, hour, min, sec, monthNum, dayNum, wkStr, weatherSprite, weatherLabel, tempStr, steps, bat, accent);
    }

    // Style 1 (Default): 居中光环 · 日月巡天 (Upper-sky East-to-West pixel sun/moon dome + optional top weather sprite)
    private function drawStyleCenteredHalo(
        dc as Dc,
        cx as Number,
        cy as Number,
        curH as Float,
        riseH as Float,
        setH as Float,
        isDaytime as Boolean,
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
        showHaloIcon as Boolean
    ) as Void {
        var ringR = 208;

        // 1. East-to-West progress across upper sky dome (0.0=9 o'clock East -> 0.5=12 o'clock Zenith -> 1.0=3 o'clock West)
        var progress = 0.5;
        if (isDaytime) {
            var daySpan = setH - riseH;
            if (daySpan < 1.0) { daySpan = 12.0; }
            progress = (curH - riseH) / daySpan;
        } else {
            var nightSpan = (riseH + 24.0) - setH;
            if (nightSpan < 1.0) { nightSpan = 12.0; }
            var elapsedNight = (curH > setH) ? (curH - setH) : (curH + 24.0 - setH);
            progress = elapsedNight / nightSpan;
        }
        if (progress < 0.0) { progress = 0.0; }
        if (progress > 1.0) { progress = 1.0; }
        var skyDeg = 180.0 - (progress * 180.0);

        // 2. Full unbroken bright-white upper sky dome arc (180° -> 0° CW) with crisp rounded end-caps
        dc.setPenWidth(5);
        dc.setColor(COL_DAY_ARC, Graphics.COLOR_TRANSPARENT);
        dc.drawArc(cx, cy, ringR, Graphics.ARC_CLOCKWISE, 180, 0);
        drawRingDot(dc, cx, cy, ringR, 180.0, 3, COL_DAY_ARC);
        drawRingDot(dc, cx, cy, ringR, 0.0, 3, COL_DAY_ARC);

        // 3. Lower hardware battery arc (center-symmetric contraction from both ends toward 6 o'clock 270°)
        var batClamped = bat;
        if (batClamped < 0) { batClamped = 0; }
        if (batClamped > 100) { batClamped = 100; }

        dc.setPenWidth(3);
        dc.setColor(COL_BAT_TRACK, Graphics.COLOR_TRANSPARENT);
        dc.drawArc(cx, cy, ringR, Graphics.ARC_COUNTER_CLOCKWISE, 184, 356);

        if (batClamped > 0) {
            var halfSpan    = (batClamped.toFloat() / 100.0) * 86.0;
            var batStartDeg = 270.0 - halfSpan;
            var batEndDeg   = 270.0 + halfSpan;
            var sInt        = Math.round(batStartDeg).toNumber();
            var eInt        = Math.round(batEndDeg).toNumber();
            var batArcCol   = (batClamped <= 20) ? accent : COL_BAT_ARC;
            var batPenW     = (batClamped <= 20) ? 5 : 4;
            if (eInt > sInt) {
                dc.setPenWidth(batPenW);
                dc.setColor(batArcCol, Graphics.COLOR_TRANSPARENT);
                dc.drawArc(cx, cy, ringR, Graphics.ARC_COUNTER_CLOCKWISE, sInt, eInt);
            }
            drawRingDot(dc, cx, cy, ringR, batStartDeg, 2, batArcCol);
            drawRingDot(dc, cx, cy, ringR, batEndDeg, 2, batArcCol);
        }

        // 5. Crisp East/West horizon anchor marks + zenith/50%-battery midpoint ticks
        dc.setPenWidth(2);
        dc.setColor(COL_SILVER, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(cx - 218, cy, cx - 198, cy);
        dc.drawLine(cx + 198, cy, cx + 218, cy);
        dc.setColor(COL_CARDINAL, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(cx, cy - 216, cx, cy - 200);
        dc.drawLine(cx, cy + 200, cx, cy + 216);

        // 5. Orbiting 7x7 Pixel Sun (day) or Pixel Crescent Moon (night) with pure-black knockout halo
        var skyRad = skyDeg * Math.PI / 180.0;
        var sx = cx + (Math.cos(skyRad) * ringR).toNumber();
        var sy = cy - (Math.sin(skyRad) * ringR).toNumber();
        dc.setColor(COL_BG, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(sx, sy, 15);
        drawCenteredPixelSprite(dc, isDaytime ? MINI_SUN_7X7 : MINI_MOON_7X7, sx, sy, 3, accent, 1);

        // 6. Optional top pixel weather icon (customizable in on-watch Settings -> 光环天气图)
        var headerY = showHaloIcon ? 132 : 122;
        var timeY   = showHaloIcon ? 224 : 222;
        var secY    = showHaloIcon ? 306 : 304;
        var botY    = showHaloIcon ? 354 : 352;

        if (showHaloIcon) {
            drawMiniPixelSprite(dc, weatherSprite, cx, 76, 4, accent, 2);
        }

        dc.setColor(COL_SILVER, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            cx,
            headerY,
            _fUi24,
            weatherLabel + " " + tempStr + " · " + monthNum.format("%d") + "/" + dayNum.format("%d") + " " + wkStr,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
        );

        // 7. Hero centered tabular time with accent circular colon
        drawTabularTime(dc, cx, timeY, _fTime134, hour, min, 6, 20, COL_WHITE, accent);

        // 8. Quiet centered numeric seconds (cleanly replacing sunrise/sunset text)
        dc.setColor(accent, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx - 22, secY, 4);
        dc.setColor(COL_SEC, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx + 8, secY, _fSec28, sec.format("%02d"), Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // 9. Calm steps & battery telemetry
        dc.setColor((bat <= 20) ? accent : COL_MUTED, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            cx,
            botY,
            _fUi20,
            formatSteps(steps) + " 步 · " + bat.format("%d") + "%",
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
        );
    }

    // Style 2: 同心秒轨 (Balanced visible 60-tick perimeter + 12s comet trail + Concentric seconds frame)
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
            var rInner = 216.0;

            if (i == sec) {
                rInner = 203.0;
                dc.setPenWidth(3);
                dc.setColor(accent, Graphics.COLOR_TRANSPARENT);
            } else if (diff >= 1 && diff <= 12) {
                rInner = (i % 5 == 0) ? 211.0 : 214.0;
                dc.setPenWidth(2);
                dc.setColor(PixelHorizonConfig.getAccentTrailHex(colorMode, diff), Graphics.COLOR_TRANSPARENT);
            } else if (i % 5 == 0) {
                rInner = 211.0;
                dc.setPenWidth(2);
                dc.setColor(COL_TICK_MAJOR, Graphics.COLOR_TRANSPARENT);
            } else {
                rInner = 216.0;
                dc.setPenWidth(2);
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

        drawTabularTime(dc, colonX, cy, _fTime116, hour, min, 5, 17, COL_WHITE, COL_WHITE);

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

    // Style 3: 60 点阵秒环 (1-2 upgraded: 60-dot uniform visible seconds track + accent comet head + numeric seconds)
    private function drawStyleDotRing60(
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
        var ringR = 218;
        for (var i = 0; i < 60; i++) {
            var deg = 90.0 - i.toFloat() * 6.0;
            var diff = (sec - i + 60) % 60;

            if (i == sec) {
                drawRingDot(dc, cx, cy, ringR, deg, 5, accent);
            } else if (diff >= 1 && diff <= 8) {
                var tr = (diff <= 2) ? 4 : ((diff <= 6) ? 3 : 2);
                drawRingDot(dc, cx, cy, ringR, deg, tr, PixelHorizonConfig.getDotTrailHex(colorMode, diff));
            } else if (i % 5 == 0) {
                drawRingDot(dc, cx, cy, ringR, deg, 3, COL_DOT_MAJOR);
            } else {
                drawRingDot(dc, cx, cy, ringR, deg, 2, COL_DOT_BASE);
            }
        }

        // Top left-sprite + right-text weather & date
        drawMiniPixelSprite(dc, weatherSprite, cx - 72, 90, 4, accent, 2);
        dc.setColor(COL_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            cx - 30,
            90,
            _fUi24,
            weatherLabel + " " + tempStr,
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER
        );
        dc.setColor(COL_SEC, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            cx - 30,
            120,
            _fUi20,
            monthNum.format("%d") + "月" + dayNum.format("%d") + "日 " + wkStr,
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER
        );

        // Hero centered tabular time with accent colon
        drawTabularTime(dc, cx, 224, _fTime134, hour, min, 6, 20, COL_WHITE, accent);

        // Centered quiet numeric seconds retained below time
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

    // Style 4: 全点阵 LED (3-2: 60-dot LED seconds pulse ring + 5x7 dot-matrix HH:MM + pixel weather)
    private function drawStyleGiantMatrix(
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
        // 1. Outer 60-second LED dot ring (0..sec lit, current second in accent)
        var ringR = 218;
        for (var s = 0; s < 60; s++) {
            var deg = 90.0 - s.toFloat() * 6.0;
            if (s == sec) {
                drawRingDot(dc, cx, cy, ringR, deg, 5, accent);
            } else if (s < sec) {
                drawRingDot(dc, cx, cy, ringR, deg, 3, COL_LED_ELAPSED);
            } else {
                drawRingDot(dc, cx, cy, ringR, deg, 2, COL_LED_UNLIT);
            }
        }

        // 2. Upper mini pixel weather + crisp temp
        drawMiniPixelSprite(dc, weatherSprite, cx, 66, 5, accent, 2);
        dc.setColor(COL_SILVER, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            cx,
            132,
            _fUi24,
            weatherLabel + " " + tempStr,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
        );

        // 3. Full 5x7 Hardware LED Dot-Matrix HH:MM
        var pitch = 12;
        var dotR = 4;
        var digitW = 4 * pitch; // 48px
        var innerGap = 16;
        var colonGap = 22;
        var topY = cy - 40;

        drawMatrixDigit(dc, hour / 10, cx - colonGap - (digitW * 2) - innerGap, topY, pitch, dotR, COL_WHITE);
        drawMatrixDigit(dc, hour % 10, cx - colonGap - digitW, topY, pitch, dotR, COL_WHITE);
        drawMatrixDigit(dc, min / 10,  cx + colonGap, topY, pitch, dotR, COL_WHITE);
        drawMatrixDigit(dc, min % 10,  cx + colonGap + digitW + innerGap, topY, pitch, dotR, COL_WHITE);

        // Colon dots aligned to matrix rows 2 & 4
        dc.setColor(accent, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, topY + (2 * pitch), 5);
        dc.fillCircle(cx, topY + (4 * pitch), 5);

        // 4. Lower date + steps/battery
        dc.setColor(COL_SILVER, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            cx,
            310,
            _fUi24,
            monthNum.format("%d") + "月" + dayNum.format("%d") + "日 · " + wkStr,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
        );

        dc.setColor((bat <= 20) ? accent : COL_MUTED, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            cx,
            352,
            _fUi20,
            formatSteps(steps) + " 步 · " + bat.format("%d") + "%",
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
        );
    }

    // Style 5: 纯白秒环 (360° pure-white outer circle + 1Hz orbiting accent seconds dot + inline seconds + lower twin)
    private function drawStyleWhiteRingSeconds(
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
        var ringR = 212;

        // 1. Uninterrupted 360° pure-white outer circle
        dc.setPenWidth(5);
        dc.setColor(COL_DAY_ARC, Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(cx, cy, ringR);

        // 2. Orbiting accent seconds dot (1Hz on hardware: 0s=90° top, clockwise 6°/sec) with black knockout halo
        var secDeg = 90.0 - (sec.toFloat() * 6.0);
        drawRingDot(dc, cx, cy, ringR, secDeg, 11, COL_BG);
        drawRingDot(dc, cx, cy, ringR, secDeg, 7, accent);

        // 3. Top centered date & weekday
        dc.setColor(COL_SILVER, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            cx,
            88,
            _fUi24,
            monthNum.format("%d") + "月" + dayNum.format("%d") + "日 · " + wkStr,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
        );

        // 4. Optically centered [116px HH:MM + 10px gap + inline accent seconds]
        var twoDigitW = dc.getTextWidthInPixels("00", _fTime116);
        var timeTotalW = (twoDigitW * 2) + 20;
        var secW = dc.getTextWidthInPixels("00", _fSec28);
        var gap = 10;
        var unitW = timeTotalW + gap + secW;
        var unitLeft = cx - (unitW / 2) + 2;
        var colonX = unitLeft + twoDigitW + 10;

        drawTabularTime(dc, colonX, 186, _fTime116, hour, min, 5, 17, COL_WHITE, accent);

        dc.setColor(accent, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            unitLeft + timeTotalW + gap,
            206,
            _fSec28,
            sec.format("%02d"),
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER
        );

        // 5. Lower twin zone: vertical hairline, lower-left weather, lower-right steps & battery
        dc.setPenWidth(1);
        dc.setColor(COL_BAT_TRACK, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(cx, 284, cx, 366);

        drawMiniPixelSprite(dc, weatherSprite, 148, 286, 4, accent, 2);
        dc.setColor(COL_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            148,
            344,
            _fUi24,
            weatherLabel + " " + tempStr,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
        );

        dc.setColor(COL_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            248,
            304,
            _fUi24,
            formatSteps(steps) + " 步",
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER
        );
        dc.setColor((bat <= 20) ? accent : COL_SILVER, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            248,
            342,
            _fUi24,
            "电量 " + bat.format("%d") + "%",
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER
        );
    }

    // Style 6: 纯白电量条 (360° pure-white seconds ring + center horizontal battery bar + lower twin)
    private function drawStyleWhiteRingBar(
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
        var ringR = 212;

        // 1. Uninterrupted 360° pure-white outer circle + 1Hz orbiting accent seconds dot
        dc.setPenWidth(5);
        dc.setColor(COL_DAY_ARC, Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(cx, cy, ringR);

        var secDeg = 90.0 - (sec.toFloat() * 6.0);
        drawRingDot(dc, cx, cy, ringR, secDeg, 11, COL_BG);
        drawRingDot(dc, cx, cy, ringR, secDeg, 7, accent);

        // 2. Top centered date & weekday
        dc.setColor(COL_SILVER, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            cx,
            82,
            _fUi24,
            monthNum.format("%d") + "月" + dayNum.format("%d") + "日 · " + wkStr,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
        );

        // 3. Centered 116px tabular time
        drawTabularTime(dc, cx, 174, _fTime116, hour, min, 5, 17, COL_WHITE, accent);

        // 4. Center horizontal hardware battery bar (0-100%, <=20% accent alert)
        var barY = 248;
        var bx0 = 104;
        var bx1 = 302;
        var batClamped = bat;
        if (batClamped < 0) { batClamped = 0; }
        if (batClamped > 100) { batClamped = 100; }
        var curX = bx0 + (((bx1 - bx0) * batClamped) / 100);
        var isLowBat = (batClamped <= 20);

        dc.setPenWidth(4);
        dc.setColor(COL_BAT_TRACK, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(bx0, barY, bx1, barY);

        if (curX > bx0) {
            dc.setColor(isLowBat ? accent : COL_BAT_ARC, Graphics.COLOR_TRANSPARENT);
            dc.drawLine(bx0, barY, curX, barY);
        }
        dc.setColor(isLowBat ? accent : COL_DAY_ARC, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(curX, barY, 4);

        dc.setColor(isLowBat ? accent : COL_SILVER, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            bx1 + 12,
            barY,
            _fUi20,
            batClamped.format("%d") + "%",
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER
        );

        // 5. Lower twin zone: left weather, right steps & battery
        dc.setPenWidth(1);
        dc.setColor(COL_BAT_TRACK, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(cx, 286, cx, 368);

        drawMiniPixelSprite(dc, weatherSprite, 148, 288, 4, accent, 2);
        dc.setColor(COL_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            148,
            346,
            _fUi24,
            weatherLabel + " " + tempStr,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
        );

        dc.setColor(COL_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            248,
            306,
            _fUi24,
            formatSteps(steps) + " 步",
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER
        );
        dc.setColor(isLowBat ? accent : COL_SILVER, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            248,
            344,
            _fUi24,
            "电量 " + batClamped.format("%d") + "%",
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER
        );
    }

    // Style 7: 河石贴边 (Preserved classic: native Venu 4 radial arcs + left/right edge brackets)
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

        drawTabularTime(dc, cx, cy - 4, _fTime134, hour, min, 6, 20, COL_WHITE, COL_WHITE);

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

    // Style 8: 极昼双轨 (Preserved classic: 62/38 golden cross split sharing central axis cx=227)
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

        drawTabularTime(dc, cx, 182, _fTime134, hour, min, 6, 20, COL_WHITE, COL_WHITE);

        dc.setColor(accent, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx - 22, 256, 4);
        dc.setColor(COL_SEC, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx + 8, 256, _fSec28, sec.format("%02d"), Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        dc.setPenWidth(1);
        dc.setColor(COL_DIVIDER_H, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(40, 284, 414, 284);
        dc.setColor(COL_DIVIDER_V, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(cx, 300, cx, 388);

        drawMiniPixelSprite(dc, weatherSprite, 142, 306, 4, accent, 2);
        dc.setColor(COL_BRIGHT_TXT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(142, 362, _fUi24, weatherLabel + " " + tempStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        dc.setColor((bat <= 20) ? accent : COL_MUTED, Graphics.COLOR_TRANSPARENT);
        dc.drawText(312, 322, _fUi20, "电量 " + bat.format("%d") + "%", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(COL_SILVER, Graphics.COLOR_TRANSPARENT);
        dc.drawText(312, 362, _fUi24, formatSteps(steps) + " 步", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    private function drawMatrixDigit(
        dc as Dc,
        digit as Number,
        ox as Number,
        oy as Number,
        pitch as Number,
        dotR as Number,
        color as Number
    ) as Void {
        if (digit < 0 || digit > 9) {
            return;
        }
        var mat = MATRIX_DIGITS[digit];
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        for (var r = 0; r < 7; r++) {
            var rowStr = mat[r];
            for (var c = 0; c < 5; c++) {
                var ch = rowStr.substring(c, c + 1);
                if (ch != null && ch.equals("1")) {
                    dc.fillCircle(ox + (c * pitch), oy + (r * pitch), dotR);
                }
            }
        }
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
        color as Number,
        colonColor as Number
    ) as Void {
        var hStr = hour.format("%02d");
        var mStr = min.format("%02d");
        var gap = (font == _fTime116) ? 10 : 12;

        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(colonX - gap, cy, font, hStr, Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.drawText(colonX + gap, cy, font, mStr, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);

        dc.setColor(colonColor, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(colonX, cy - 3 - halfGap, dotR);
        dc.fillCircle(colonX, cy - 3 + halfGap, dotR);
    }

    private function drawCenteredPixelSprite(
        dc as Dc,
        sprite as Array<String>,
        centerX as Number,
        centerY as Number,
        pitch as Number,
        accent as Number,
        dotR as Number
    ) as Void {
        var rows = sprite.size();
        if (rows == 0) { return; }
        var cols = sprite[0].length();
        var ox = centerX - (((cols - 1) * pitch) / 2);
        var oy = centerY - (((rows - 1) * pitch) / 2);

        for (var r = 0; r < rows; r++) {
            var line = sprite[r];
            for (var c = 0; c < cols; c++) {
                var ch = line.substring(c, c + 1);
                if (ch == null || ch.equals("0")) {
                    continue;
                }
                var px = ox + (c * pitch);
                var py = oy + (r * pitch);
                if (ch.equals("2")) {
                    dc.setColor(accent, Graphics.COLOR_TRANSPARENT);
                } else {
                    dc.setColor(COL_WHITE, Graphics.COLOR_TRANSPARENT);
                }
                dc.fillCircle(px, py, dotR);
            }
        }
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
        style as Number,
        colorMode as Number
    ) as Void {
        var sx = ((min % 3) - 1) * 2;
        var sy = (((min / 3) % 3) - 1) * 2;
        var ax = cx + sx;
        var ay = cy + sy;

        if (style == 3) {
            var pitch = 12;
            var digitW = 4 * pitch;
            var innerGap = 16;
            var colonGap = 22;
            var topY = ay - 40;
            var dimAcc = PixelHorizonConfig.getAccentDimHex(colorMode);

            drawMatrixDigit(dc, hour / 10, ax - colonGap - (digitW * 2) - innerGap, topY, pitch, 3, COL_AOD_TIME);
            drawMatrixDigit(dc, hour % 10, ax - colonGap - digitW, topY, pitch, 3, COL_AOD_TIME);
            drawMatrixDigit(dc, min / 10,  ax + colonGap, topY, pitch, 3, COL_AOD_TIME);
            drawMatrixDigit(dc, min % 10,  ax + colonGap + digitW + innerGap, topY, pitch, 3, COL_AOD_TIME);

            dc.setColor(dimAcc, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(ax, topY + (2 * pitch), 4);
            dc.fillCircle(ax, topY + (4 * pitch), 4);

            var ledSub = monthNum.format("%d") + "月" + dayNum.format("%d") + "日 · " + wkStr;
            dc.setColor(COL_AOD_SUB, Graphics.COLOR_TRANSPARENT);
            dc.drawText(ax, ay + 84, _fUi20, ledSub, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            return;
        }

        var timeY = (style == 7) ? (ay - 18) : ay;
        drawTabularTime(dc, ax, timeY, _fTime116, hour, min, 4, 16, COL_AOD_TIME, COL_AOD_TIME);

        if (style != 1) {
            var subY = (style == 7) ? (ay + 58) : (ay + 88);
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
