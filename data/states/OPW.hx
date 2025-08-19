private var _sides = {left: 0x0001, right: 0x0010};

var player:FlxSprite; 
var _plrSpr:FlxSprite;
var facing:String = 'down';
var isMoving:Bool = false;
var speed = 100;

// todo: read shit from a json or smth
var mapHitboxData = [
    [120, 100, 100, 200],
    [900, 432, 500, 100]
];

var _collideGroup;

function create() {
    _collideGroup = new FlxGroup();
    add(_collideGroup); // comment/remove this line to hide the boxes

    for (hb in mapHitboxData) {
        var hitbox = new FlxSprite(hb[0], hb[1]);
        hitbox.makeGraphic(hb[2], hb[3], FlxColor.CYAN);
        hitbox.updateHitbox();
        hitbox.immovable = true;
        _collideGroup.add(hitbox);
    }

    // todo: replace this to an FlxObject, only using sprite as debugging rn
    player = new FlxSprite();
    player.makeGraphic(20, 20, 0xffff0000);
    player.updateHitbox();
    player.screenCenter();

    _plrSpr = new FlxSprite();
    _plrSpr.frames = Paths.getFrames('world/PLACEHOLDER_colin');
    _plrSpr.facing = _sides.left;
    _plrSpr.setFacingFlip(_sides.left, false, false);
    _plrSpr.setFacingFlip(_sides.right, true, false);
    player.drag.x = player.drag.y = 1500;

    for (anim in ['horiz', 'up', 'down']) {
        _plrSpr.animation.addByIndices('walk-' + anim, 'move-' + anim, [0, 1, 2, 1], '', 6, true);
        _plrSpr.animation.addByIndices('idle-' + anim, 'move-' + anim, [1], '');
    }

    add(_plrSpr);
    add(player);

    _plrSpr.animation.play('idle-down');
}

function update(elapsed:Float) {
    if (controls.BACK) FlxG.switchState(new MainMenuState());

    var _speed = speed;

    var up:Bool = controls.UP;
    var down:Bool = controls.DOWN;
    var left:Bool = controls.LEFT;
    var right:Bool = controls.RIGHT;

    if (FlxG.keys.pressed.SHIFT)
        _speed *= 2;

    if (up && down) up = down = false;
    if (left && right) left = right = false;

    if (up || down || left || right) {
        isMoving = true;
        if (up) {
            facing = 'up';
            _plrSpr.facing = _sides.left;
            player.velocity.y = -_speed;
        } else if (down) {
            facing = 'down';
            _plrSpr.facing = _sides.left;
            player.velocity.y = _speed;
        } else if (left) {
            facing = 'left';
            _plrSpr.facing = _sides.left;
            player.velocity.x = -_speed;
        } else if (right) {
            facing = 'right';
            _plrSpr.facing = _sides.right;
            player.velocity.x = _speed;
        }
    } else isMoving = false;

    var action:String = isMoving ? 'walk' : 'idle';
    switch (facing) {
        case 'left', 'right':
            _plrSpr.animation.play(action + '-horiz');

        case 'up':
            _plrSpr.animation.play(action + '-up');

        case 'down':
            _plrSpr.animation.play(action + '-down');
    }

    _plrSpr.setPosition(player.x - 32, player.y - 110);
}

//prevents jittery movement while moving against a wall
function postUpdate()
    FlxG.collide(player, _collideGroup);