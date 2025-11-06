import flixel.FlxObject;

import jammin.openworld.MapSprite;

private var _sides = {left: 0x0001, right: 0x0010};

var player:FlxSprite; 
var _plrSpr:FlxSprite;
var walkSpeed = 100;


var hitboxGrp;
var mapObjs;

function create() {
    hitboxGrp = new FlxGroup();
    mapObjs = new FlxGroup();
    add(mapObjs);
    add(hitboxGrp);

    player = new FlxSprite().makeSolid(30, 30, FlxColor.RED);
    //player = new FlxObject(0,0,20,20);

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
    for(i in mapObjs) i.destroy();

    var raw:String = Assets.getText(Paths.json('world/rooms/' + mapName));
    var mapData = Json.parse(raw);

    for (obj in mapData.objects) {
        var spr:MapSprite = new MapSprite(obj, mapName);
        mapObjs.add(spr);
        if (spr.isHitbox) hitboxGrp.add(spr);
    }

    player.setPosition(mapData.spawnPos.x, mapData.spawnPos.y);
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

    _plrSpr.setPosition(player.x + ((player.width/2) - (_plrSpr.width/2)), player.y - (_plrSpr.height - (player.height/2)) + 20);
}

//prevents jittery movement while moving against a wall
function postUpdate()
    FlxG.collide(player, hitboxGrp);