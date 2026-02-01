class OPWChar extends FunkinSprite {

    public var controllable:Bool = false;

    public function new(x:Int, y:Int, size:Int) {
        super(x, y);
        makeSolid(size, size, FlxColor.RED);
    }

    function updateInput(c) {
        
    }
}