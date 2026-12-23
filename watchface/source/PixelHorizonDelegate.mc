import Toybox.Complications;
import Toybox.Lang;
import Toybox.WatchUi;

class PixelHorizonDelegate extends WatchUi.WatchFaceDelegate {

    function initialize() {
        WatchFaceDelegate.initialize();
    }

    // Layout-aware long-press across all 8 styles
    function onPress(clickEvent as WatchUi.ClickEvent) as Boolean {
        if (!(Toybox has :Complications)) {
            return false;
        }
        var coords = clickEvent.getCoordinates();
        var x = coords[0];
        var y = coords[1];
        var style = PixelHorizonConfig.getStyle();

        try {
            if (style == 4 || style == 5 || style == 7) {
                // Style 5 (纯白秒环), Style 6 (纯白电量条), Style 8 (极昼双轨): Lower-left = Weather, Lower-right = Steps
                if (y >= 274) {
                    if (x < 227 && (Complications has :COMPLICATION_TYPE_CURRENT_TEMPERATURE)) {
                        Complications.exitTo(new Complications.Id(Complications.COMPLICATION_TYPE_CURRENT_TEMPERATURE));
                        return true;
                    }
                    if (x >= 227 && (Complications has :COMPLICATION_TYPE_STEPS)) {
                        Complications.exitTo(new Complications.Id(Complications.COMPLICATION_TYPE_STEPS));
                        return true;
                    }
                }
                return false;
            }

            if (y <= 155 && (Complications has :COMPLICATION_TYPE_CURRENT_TEMPERATURE)) {
                Complications.exitTo(new Complications.Id(Complications.COMPLICATION_TYPE_CURRENT_TEMPERATURE));
                return true;
            }
            if (y >= 300 && (Complications has :COMPLICATION_TYPE_STEPS)) {
                Complications.exitTo(new Complications.Id(Complications.COMPLICATION_TYPE_STEPS));
                return true;
            }
        } catch (ex) {
            return false;
        }
        return false;
    }
}
