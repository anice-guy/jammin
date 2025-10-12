function create() {
    introLength = 0;
    FlxG.camera._fxFadeColor = FlxColor.BLACK;
    FlxG.camera._fxFadeAlpha = 1;
    camHUD.alpha = 0.001;
}

function stepHit(curStep) {
    switch (curStep) {
        case 48:
            FlxG.camera.fade(FlxColor.BLACK, (Conductor.stepCrochet/1000)*100, true);

    }
}