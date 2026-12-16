import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class PixelHorizonApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state as Dictionary?) as Void {
    }

    function onStop(state as Dictionary?) as Void {
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        return [ new PixelHorizonView(), new PixelHorizonDelegate() ];
    }

    function getSettingsView() as [Views] or [Views, InputDelegates] or Null {
        var menu = new PixelHorizonSettingsMenu();
        var delegate = new PixelHorizonSettingsDelegate();
        return [ menu, delegate ];
    }

    function onSettingsChanged() as Void {
        WatchUi.requestUpdate();
    }
}
