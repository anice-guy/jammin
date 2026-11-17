var blox = new FunkinSprite(10, 10, Paths.image('hud/roblox/blox'));
var chat = new FunkinSprite(0, 10, Paths.image('hud/roblox/chat'));
var more = new FunkinSprite(0, 10, Paths.image('hud/roblox/more'));

function postCreate() {
    chat.x = (blox.x + blox.width) + 10;
    more.x = (FlxG.width - more.width) - 10;

    for (thing in [blox, chat, more]) {
        thing.camera = camOther;
        add(thing);
    }
}

function postUpdate() {
    if (actualFuckingWOrkingMouseOverlaps(blox, camOther) && FlxG.mouse.justPressed) pauseGame();
}

function actualFuckingWOrkingMouseOverlaps(object:FlxObject, ?Camera:FlxCamera):Bool{
    var result:Bool = true;
    if (Camera == null) Camera = FlxG.camera;

    if (object != null) result = object.overlapsPoint(FlxG.mouse.getPositionInCameraView(Camera), true, Camera);
    else return false;

    return result;
}