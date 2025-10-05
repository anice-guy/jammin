var fenni:FunkinSprite;
importScript('data/camother');

function create() {
    fenni = new FunkinSprite(0, -100, Paths.image('hud/fennibleh'));
    fenni.camera = camOther;
    fenni.screenCenter(0x01);
    fenni.x += 290;
    fenni.addAnim('blehh', 'fennibleh bleh', 24, false, true);
    add(fenni);
}

function onEvent(e)
    if (e.event.name == 'fenni blehh') fenni.playAnim('blehh');
