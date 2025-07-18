var plr:Flxplr;
var speed:Int = 100;

function create() {
    plr = new FlxSprite();
    plr.frames = Paths.getFrames('world/PLACEHOLDER_colin');

    for (anim in ['horiz', 'up', 'down']) {
        plr.animation.addByIndices('walk-' + anim, 'move-' + anim, [0, 1, 2, 1], '', 6, true);
        plr.animation.addByIndices('idle-' + anim, 'move-' + anim, [1], '');
    }

    plr.animation.play('idle-down');
    plr.screenCenter();
    add(plr);
}

function update() {
    var upP:Bool = controls.UP_P;
    var downP:Bool = controls.DOWN_P;
    var leftP:Bool = controls.LEFT_P;
    var rightP:Bool = controls.RIGHT_P;
        
    if (up) plr.velocity.y = -speed;
    else if (down) plr.velocity.y = speed;
    else plr.velocity.y = 0;
        
    if (left) plr.velocity.x = -speed;
    else if (right) plr.velocity.x = speed;
    else plr.velocity.x = 0;

    if (controls.BACK)
	    FlxG.switchState(new ModState('JamminMenuState'));
}

