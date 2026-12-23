import Toybox.Complications;
import Toybox.Lang;
import Toybox.WatchUi;

class PixelHorizonDelegate extends WatchUi.WatchFaceDelegate {

    function initialize() {
        WatchFaceDelegate.initialize();
    }

    // Unified layout-aware long-press across all 4 styles: Top = Weather, Bottom = Steps
    function onPress(clickEvent as WatchUi.ClickEvent) as Boolean {
        if (!(Toybox has :Complications)) {
            return false;
        }
        var coords = clickEvent.getCoordinates();
        var y = coords[1];

        try {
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
