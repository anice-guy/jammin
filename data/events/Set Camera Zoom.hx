function onEvent(e) {
    var vars = e.event.params;
    if (e.event.name == 'Set Camera Zoom') {
        defaultCamZoom = vars[0];
        if (vars[1]) FlxG.camera.zoom = vars[0];
    }
}
