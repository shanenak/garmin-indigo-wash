using Toybox.Application;
using Toybox.WatchUi;

class IndigoWashApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state) {
    }

    function onStop(state) {
    }

    function getInitialView() {
        return [ new IndigoWashView() ];
    }

}
