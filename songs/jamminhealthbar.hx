function postCreate() { for (s in ['jammin', 'pushin']) if (curSong == s) break; else return;
    healthBarBG.loadGraphic(Paths.image('hud/healthBarJammin'));
    healthBarBG.y = FlxG.height * 0.86;
    healthBarBG.screenCenter(FlxAxes.X);

    healthBar.x = healthBarBG.x + 29;
    healthBar.y = healthBarBG.y + 25;
}