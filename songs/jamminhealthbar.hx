function postCreate() {
    var shouldApply = false;

    for (s in ['jammin', 'pushin']) // add song names here in the future
        if (curSong == s) {
            shouldApply = true;
            break;
        }

    if (shouldApply) {
        healthBarBG.loadGraphic(Paths.image('hud/healthBarJammin'));
        healthBarBG.y = FlxG.height * 0.86;
        healthBarBG.screenCenter(0x01);

        healthBar.x = healthBarBG.x + 29;
        healthBar.y = healthBarBG.y + 25;
    }
}