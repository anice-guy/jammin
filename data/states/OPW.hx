import flixel.FlxObject;
import jammin.openworld.objects.MapObject;
import flixel.util.FlxDirection;
import funkin.backend.system.Controls.Control;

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

    _plrSpr = new FunkinSprite(0, 0, Paths.image('world/characters/lin'));
    _plrSpr.facing = FlxDirection.DOWN;
    _plrSpr.setFacingFlip(FlxDirection.LEFT, false, false);
    _plrSpr.setFacingFlip(FlxDirection.RIGHT, true, false);
    //player.drag.x = player.drag.y = 1500;

    for (anim in ['horiz', 'up', 'down']) {
        _plrSpr.addAnim('walk-' + anim, anim, 6, true, false, [0, 1, 2, 1]);
        _plrSpr.addAnim('idle-' + anim, anim, 1, true, true, [1]);
    }

    add(_plrSpr);
    add(player);

    _plrSpr.playAnim('idle-down');
    _plrSpr.width = _plrSpr.height = 30;
    _plrSpr.centerOffsets();
    loadMap('testin');
}

function loadMap(mapName:String) {
    for(i in mapObjs) i.destroy();

    var raw:String = Assets.getText(Paths.json('world/rooms/' + mapName));
    var mapData = Json.parse(raw);

    for (obj in mapData.objects) {
        var spr:MapObject = new MapObject(obj, mapName);
        mapObjs.add(spr);
        if (spr.isHitbox) hitboxGrp.add(spr);
    }

    player.setPosition(mapData.spawnPos.x, mapData.spawnPos.y);
}


var facing = 'down';
function update(elapsed:Float) {
    if (controls.BACK) FlxG.switchState(new MainMenuState());

    var left = controls.LEFT;
    var down = controls.DOWN;
    var up = controls.UP;
    var right = controls.RIGHT;

    var walkSpeed = walkSpeed;

    if (FlxG.keys.pressed.SHIFT)
        walkSpeed *= 2;

    walkSpeed += elapsed; //deltatime maybe ??

    if (left && right) left = right = false;
    if (down && up) down = up = false;

    if (_plrSpr == null) return;

    if (left) {
        _plrSpr.facing = FlxDirection.LEFT;
        player.velocity.x = -walkSpeed;
    } if (right) {
        _plrSpr.facing = FlxDirection.RIGHT;
        player.velocity.x = walkSpeed;
    }

    if (up) {
        _plrSpr.facing = FlxDirection.UP;
        player.velocity.y = -walkSpeed;
    } if (down) {
        _plrSpr.facing = FlxDirection.DOWN;
        player.velocity.y = walkSpeed;
    }

    if (right || left) player.velocity.y = 0;
    if (up || down) player.velocity.x = 0;

    var action:String = (player.velocity.x != 0 || player.velocity.y != 0) ? 'walk' : 'idle';
    switch (_plrSpr.facing) {
        case FlxDirection.UP:
            _plrSpr.playAnim(action + '-up');
            
        case FlxDirection.DOWN:
            _plrSpr.playAnim(action + '-down');

        default:
            _plrSpr.playAnim(action + '-horiz');
    }

    _plrSpr.setPosition(player.x, player.y);
}

//prevents jittery movement while moving against a wall
function postUpdate()
    FlxG.collide(player, hitboxGrp);

enum ActorState {
    IDLE,
    TALKING,
    WALKING(dir:FlxDirection),
    RUNNING(dir:FlxDirection),
}