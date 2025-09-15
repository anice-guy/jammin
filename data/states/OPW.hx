import flixel.FlxObject;
private var _sides = {left: 0x0001, right: 0x0010};

var player:FlxSprite; 
var _plrSpr:FlxSprite;
var walkSpeed = 100;


var hitboxGrp;
var sprGrp;

function create() {
    hitboxGrp = new FlxGroup();
    sprGrp = new FlxGroup();
    add(sprGrp);
    add(hitboxGrp);

    player = new FlxObject(0,0,20,20);

    _plrSpr = new FlxSprite();
    _plrSpr.frames = Paths.getFrames('world/characters/PLACEHOLDER_colin');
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

    loadMap('testin');
}

function loadMap(mapName:String) {
    for(i in hitboxGrp) i.destroy();
    for(i in sprGrp) i.destroy();

    var raw:String = Assets.getText(Paths.json('world/rooms/' + mapName));
    var mapData = Json.parse(raw);

    for (hb in mapData.hitboxes) {
        var hitbox = new FlxSprite(hb[0], hb[1]);
        hitbox.makeGraphic(hb[2], hb[3], FlxColor.CYAN);
        hitbox.updateHitbox();
        hitbox.immovable = true;
        if (hb[4] != null) hitbox.visible = hb[4];
        hitboxGrp.add(hitbox);
    }

    for (esprit in mapData.sprites) {
        var spr = new FlxSprite(esprit.x, esprit.y, Paths.image('world/'+esprit.spr));
        if (Reflect.hasField(esprit, 'scale')) {
            spr.scale.set(esprit.scale.x, esprit.scale.y);
            spr.updateHitbox();
        }
        sprGrp.add(spr);
    }
    player.setPosition(mapData.startPos[0], mapData.startPos[1]);
}


var facing = 'down';
function update(elapsed:Float) {
    if (controls.BACK) FlxG.switchState(new MainMenuState());

    var walkSpeed = walkSpeed;
    var isMoving = false;

    var up:Bool = controls.UP;
    var down:Bool = controls.DOWN;
    var left:Bool = controls.LEFT;
    var right:Bool = controls.RIGHT;

    if (FlxG.keys.pressed.SHIFT)
        walkSpeed *= 2;

    walkSpeed += elapsed; //deltatime maybe ??

    if (up && down) up = down = false;
    if (left && right) left = right = false;

    if (_plrSpr == null) return;
    if (up || down || left || right) {
        isMoving = true;
        if (up) {
            facing = 'up';
            _plrSpr.facing = _sides.left;
            player.velocity.y = -walkSpeed;
        } else if (down) {
            facing = 'down';
            _plrSpr.facing = _sides.left;
            player.velocity.y = walkSpeed;
        } else if (left) {
            facing = 'left';
            _plrSpr.facing = _sides.left;
            player.velocity.x = -walkSpeed;
        } else if (right) {
            facing = 'right';
            _plrSpr.facing = _sides.right;
            player.velocity.x = walkSpeed;
        }
    }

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
    FlxG.collide(player, hitboxGrp);