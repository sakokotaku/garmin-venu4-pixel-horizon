import Toybox.Application.Storage;
import Toybox.Lang;
import Toybox.WatchUi;

module PixelHorizonConfig {
    const KEY_STYLE     = "ph_style";     // 0=居中光环, 1=同心秒轨, 2=60点阵秒环, 3=全点阵LED, 4=纯白秒环, 5=纯白电量条, 6=河石贴边, 7=极昼双轨
    const KEY_COLOR     = "ph_color";     // 0=国际橙红 (#FF5A26), 1=纯粹极简白 (#FFFFFF)
    const KEY_HALO_ICON = "ph_halo_icon"; // 0=隐藏(推荐), 1=显示 (仅作用于 1·居中光环 顶部像素天气图)
    const STYLE_COUNT   = 8;

    function getStyle() as Number {
        var v = Storage.getValue(KEY_STYLE);
        if (v instanceof Number && v >= 0 && v < STYLE_COUNT) {
            return v;
        }
        return 0;
    }

    function setStyle(style as Number) as Void {
        Storage.setValue(KEY_STYLE, style % STYLE_COUNT);
    }

    function getColorMode() as Number {
        var v = Storage.getValue(KEY_COLOR);
        if (v instanceof Number && v >= 0 && v <= 1) {
            return v;
        }
        return 0;
    }

    function setColorMode(mode as Number) as Void {
        Storage.setValue(KEY_COLOR, mode % 2);
    }

    function getHaloWeatherIcon() as Number {
        var v = Storage.getValue(KEY_HALO_ICON);
        if (v instanceof Number && v >= 0 && v <= 1) {
            return v;
        }
        return 0;
    }

    function setHaloWeatherIcon(show as Number) as Void {
        Storage.setValue(KEY_HALO_ICON, show % 2);
    }

    function getHaloIconLabel(show as Number) as String {
        if (show == 1) {
            return "显示";
        }
        return "隐藏（推荐）";
    }

    function getStyleLabel(style as Number) as String {
        if (style == 1) {
            return "2 · 同心秒轨";
        } else if (style == 2) {
            return "3 · 60点阵秒环";
        } else if (style == 3) {
            return "4 · 全点阵LED";
        } else if (style == 4) {
            return "5 · 纯白秒环";
        } else if (style == 5) {
            return "6 · 纯白电量条";
        } else if (style == 6) {
            return "7 · 河石贴边";
        } else if (style == 7) {
            return "8 · 极昼双轨";
        }
        return "1 · 居中光环";
    }

    function getColorLabel(mode as Number) as String {
        if (mode == 1) {
            return "纯粹极简白";
        }
        return "国际橙红";
    }

    function getAccentHex(mode as Number) as Number {
        if (mode == 1) {
            return 0xFFFFFF;
        }
        return 0xFF5A26;
    }

    function getAccentDimHex(mode as Number) as Number {
        if (mode == 1) {
            return 0x6E7582;
        }
        return 0x7A3219;
    }

    // Balanced 4-level fade for Style 2 (同心秒轨) 12-second comet trail, blending smoothly into visible base ticks
    function getAccentTrailHex(mode as Number, diff as Number) as Number {
        if (mode == 1) {
            if (diff <= 3) { return 0xE4E9F2; }
            if (diff <= 6) { return 0xBCC4D4; }
            if (diff <= 9) { return 0x95A0B2; }
            return 0x758094;
        }
        if (diff <= 3) { return 0xE05428; }
        if (diff <= 6) { return 0xBD4B2A; }
        if (diff <= 9) { return 0x964838; }
        return 0x75524F;
    }

    // Short 8-second fade for Style 3 (60点阵秒环) dot comet trail
    function getDotTrailHex(mode as Number, diff as Number) as Number {
        if (mode == 1) {
            if (diff <= 2) { return 0xE4E9F2; }
            if (diff <= 4) { return 0xBCC4D4; }
            if (diff <= 6) { return 0x95A0B2; }
            return 0x758094;
        }
        if (diff <= 2) { return 0xE05428; }
        if (diff <= 4) { return 0xBD4B2A; }
        if (diff <= 6) { return 0x964838; }
        return 0x75524F;
    }
}

class PixelHorizonSettingsMenu extends WatchUi.Menu2 {
    function initialize() {
        Menu2.initialize({ :title => "Pixel Horizon" });

        var style = PixelHorizonConfig.getStyle();
        var color = PixelHorizonConfig.getColorMode();
        var haloIcon = PixelHorizonConfig.getHaloWeatherIcon();

        addItem(new WatchUi.MenuItem(
            "表盘样式",
            PixelHorizonConfig.getStyleLabel(style),
            :style,
            null
        ));

        addItem(new WatchUi.MenuItem(
            "点缀配色",
            PixelHorizonConfig.getColorLabel(color),
            :color,
            null
        ));

        addItem(new WatchUi.MenuItem(
            "光环天气图",
            PixelHorizonConfig.getHaloIconLabel(haloIcon),
            :halo_icon,
            null
        ));
    }
}

class PixelHorizonSettingsDelegate extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :style) {
            var nextStyle = (PixelHorizonConfig.getStyle() + 1) % PixelHorizonConfig.STYLE_COUNT;
            PixelHorizonConfig.setStyle(nextStyle);
            item.setSubLabel(PixelHorizonConfig.getStyleLabel(nextStyle));
        } else if (id == :color) {
            var nextColor = (PixelHorizonConfig.getColorMode() + 1) % 2;
            PixelHorizonConfig.setColorMode(nextColor);
            item.setSubLabel(PixelHorizonConfig.getColorLabel(nextColor));
        } else if (id == :halo_icon) {
            var nextIcon = (PixelHorizonConfig.getHaloWeatherIcon() + 1) % 2;
            PixelHorizonConfig.setHaloWeatherIcon(nextIcon);
            item.setSubLabel(PixelHorizonConfig.getHaloIconLabel(nextIcon));
        }
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
    }
}
