var fenni:FlxSprite;

function postCreate() {
    fenni = new FlxSprite(0, -100);
    fenni.frames = Paths.getFrames('hud/fennibleh');
    fenni.animation.addByPrefix('blehh', 'fennibleh bleh', 24, false, true);
    fenni.camera = camOther;
    fenni.screenCenter(FlxAxes.X);
    fenni.x += 290;
    add(fenni);
}

function onEvent(e)
    if (e.event.name == 'fenni blehh') fenni.animation.playAnim('blehh');
