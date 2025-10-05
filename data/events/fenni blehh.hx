var fenni;

function postCreate() {
    fenni = new FunkinSprite(0, -100, Paths.image('hud/fennibleh'));
    fenni.addAnim('popup', 'fennibleh bleh', 24, false, true);
    fenni.camera = camOther;
    fenni.screenCenter(FlxAxes.X);
    fenni.x += 290;
    add(fenni);
}

function onEvent(e) {
    if (e.event.name == 'fenni blehh') {
        fenni.playAnim('popup');
    }
}
