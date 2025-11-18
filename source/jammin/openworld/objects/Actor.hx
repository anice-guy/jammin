import flixel.util.FlxDirection;

enum ActorState {
    IDLE,
    TALKING, //this might not be used in like. months.
    WALKING(dir:FlxDirection),
    RUNNING(dir:FlxDirection),
}

class Actor extends FunkinSprite {
    public var charData:Dynamic; 

    public function new(x, y, charName) {
        var raw:String = Assets.getText(Paths.json('world/character/' + charName));
        charData = Json.parse(raw);

        super(x, y, Paths.image(charData.graphic));
        width = height = 40; //rpgmaker tile size
        centerOffsets();
    }

    public override function update(elapsed:Float) {
        super.update(elapsed);
    }
}