function onEvent(e) {
    var p = e.event.params;
    if (e.event.name == 'Camera Alpha') {
        var cam:FlxCamera;
        switch(p[0]){
            case 'camGame':
                cam = FlxG.camera;
            case 'camHUD':
                cam = camHUD;
            case 'camOther':
                cam = camOther;
        }
        FlxTween.tween(cam, {alpha: p[1]}, (Conductor.stepCrochet/1000)*p[2]);
    }
}