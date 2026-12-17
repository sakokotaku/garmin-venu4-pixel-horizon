import Toybox.Complications;
import Toybox.Lang;
import Toybox.WatchUi;

class PixelHorizonDelegate extends WatchUi.WatchFaceDelegate {

    function initialize() {
        WatchFaceDelegate.initialize();
    }

    // Layout-aware long-press: jumps to native Weather or Steps on all 4 styles
    function onPress(clickEvent as WatchUi.ClickEvent) as Boolean {
        if (!(Toybox has :Complications)) {
            return false;
        }
        var coords = clickEvent.getCoordinates();
        var x = coords[0];
        var y = coords[1];
        var style = PixelHorizonConfig.getStyle();

        try {
            if (style == 0 || style == 1 || style == 2) {
                // Style 0 (河石贴边), Style 1 (同心秒轨), Style 2 (48点阵环): Top = Weather, Bottom = Steps
                if (y <= 155 && (Complications has :COMPLICATION_TYPE_CURRENT_TEMPERATURE)) {
                    Complications.exitTo(new Complications.Id(Complications.COMPLICATION_TYPE_CURRENT_TEMPERATURE));
                    return true;
                }
                if (y >= 300 && (Complications has :COMPLICATION_TYPE_STEPS)) {
                    Complications.exitTo(new Complications.Id(Complications.COMPLICATION_TYPE_STEPS));
                    return true;
                }
            } else if (y >= 274) {
                // Style 3 (极昼双轨): Lower-left = Weather, Lower-right = Steps
                if (x < 227 && (Complications has :COMPLICATION_TYPE_CURRENT_TEMPERATURE)) {
                    Complications.exitTo(new Complications.Id(Complications.COMPLICATION_TYPE_CURRENT_TEMPERATURE));
                    return true;
                }
                if (x >= 227 && (Complications has :COMPLICATION_TYPE_STEPS)) {
                    Complications.exitTo(new Complications.Id(Complications.COMPLICATION_TYPE_STEPS));
                    return true;
                }
            }
        } catch (ex) {
            return false;
        }
        return false;
    }
}
