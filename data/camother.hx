public var camOther:FlxCamera;

public function createCam() {
    camOther = new FlxCamera();
    camOther.bgColor = 0;
    FlxG.cameras.add(camOther, false);
}

createCam();
//this code sucks lmao