public var camOther:FlxCamera;

function create() {
    camOther = new FlxCamera();
    camOther.bgColor = 0;
    FlxG.cameras.add(camOther, false);
}