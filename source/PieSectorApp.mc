import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class PieSectorApp extends Application.AppBase {
    private var _view as PieSectorView?;

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state as Dictionary?) as Void {
    }

    function onStop(state as Dictionary?) as Void {
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        _view = new PieSectorView();
        return [_view];
    }

    function onSettingsChanged() as Void {
        if (_view != null) {
            _view.loadSettings();
        }
        WatchUi.requestUpdate();
    }
}
