import Toybox.Application.Storage;
import Toybox.Lang;
import Toybox.WatchUi;

module PixelHorizonConfig {
    const KEY_STYLE = "ph_style"; // 0=河石贴边, 1=同心秒轨, 2=48点阵环, 3=极昼双轨
    const KEY_COLOR = "ph_color"; // 0=国际橙红 (#FF5A26), 1=纯粹极简白 (#FFFFFF)

    function getStyle() as Number {
        var v = Storage.getValue(KEY_STYLE);
        if (v instanceof Number && v >= 0 && v <= 3) {
            return v;
        }
        return 0;
    }

    function setStyle(style as Number) as Void {
        Storage.setValue(KEY_STYLE, style % 4);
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

    function getStyleLabel(style as Number) as String {
        if (style == 1) {
            return "2 · 同心秒轨";
        } else if (style == 2) {
            return "3 · 48点阵环";
        } else if (style == 3) {
            return "4 · 极昼双轨";
        }
        return "1 · 河石贴边";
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

    // Smooth 4-level fade for Style 2 (同心秒轨) 12-second comet trail
    function getAccentTrailHex(mode as Number, diff as Number) as Number {
        if (mode == 1) {
            if (diff <= 3) { return 0xC8CED8; }
            if (diff <= 6) { return 0x8C929D; }
            if (diff <= 9) { return 0x565C66; }
            return 0x30353E;
        }
        if (diff <= 3) { return 0xCC4820; }
        if (diff <= 6) { return 0x923418; }
        if (diff <= 9) { return 0x5C2211; }
        return 0x33160E;
    }
}

class PixelHorizonSettingsMenu extends WatchUi.Menu2 {
    function initialize() {
        Menu2.initialize({ :title => "Pixel Horizon" });

        var style = PixelHorizonConfig.getStyle();
        var color = PixelHorizonConfig.getColorMode();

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
    }
}

class PixelHorizonSettingsDelegate extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :style) {
            var nextStyle = (PixelHorizonConfig.getStyle() + 1) % 4;
            PixelHorizonConfig.setStyle(nextStyle);
            item.setSubLabel(PixelHorizonConfig.getStyleLabel(nextStyle));
        } else if (id == :color) {
            var nextColor = (PixelHorizonConfig.getColorMode() + 1) % 2;
            PixelHorizonConfig.setColorMode(nextColor);
            item.setSubLabel(PixelHorizonConfig.getColorLabel(nextColor));
        }
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
    }
}
