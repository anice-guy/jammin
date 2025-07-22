var plr:FlxSprite;
var speed:Int = 150;
var sides = {left: 0x0001, right: 0x0010};

function create() {
    plr = new FlxSprite();
    plr.frames = Paths.getFrames('world/PLACEHOLDER_colin');
    plr.facing = sides.left;
    plr.setFacingFlip(sides.left, false, false);
    plr.setFacingFlip(sides.right, true, false);
    plr.drag.x = plr.drag.y = 1300; // whatever this is lmao

    for (anim in ['horiz', 'up', 'down']) {
        plr.animation.addByIndices('walk-' + anim, 'move-' + anim, [0, 1, 2, 1], '', 6, true);
        plr.animation.addByIndices('idle-' + anim, 'move-' + anim, [1], '');
    }

    plr.animation.play('idle-down');
    plr.screenCenter();
    plr.updateHitbox(); // set hitbox as the idle anim size
    add(plr);
}

function movement() {
    var up:Bool = controls.UP;
    var down:Bool = controls.DOWN;
    var left:Bool = controls.LEFT;
    var right:Bool = controls.RIGHT;

    if (up && down) up = down = false;
    if (left && right) left = right = false;

    if (up || down || left || right) {
        if (up) {
            plr.facing = sides.left;
            plr.velocity.y = -speed;
        } else if (down) {
            plr.facing = sides.left;
            plr.velocity.y = speed;
        } else if (left) {
            plr.facing = sides.left;
            plr.velocity.x = -speed;
        } else if (right) {
            plr.facing = sides.right;
            plr.velocity.x = speed;
        }

        if (up) plr.animation.play('walk-up');
        else if (down) plr.animation.play('walk-down');
        else if (left || right) plr.animation.play('walk-horiz');
    }
} 

function update() {
    if (controls.BACK) FlxG.switchState(new ModState('JamminMenuState'));
   movement();
}

