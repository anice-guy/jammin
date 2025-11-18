import jammin.openworld.objects.Actor;

class MapObject extends FunkinSprite {
    public var type:String;
    public var isHitbox:Bool = false;
    private var tint = 0xFFFFFFFF;

    public function new(data:Dynamic, mapName:String) {
        this.type = data.type;

        if (type != 'npc')
            super(data.position.x, data.position.y);
        else 
            return new NPC(data.position.x, data.position.y, data.charName);

        switch (type) {
            case "graphic":
                loadSprite(Paths.image('world/' + mapName + '/' + data.texture));
                if (data.color != null)
                    color = FlxColor.fromRGB(data.color.r, data.color.g, data.color.b);
                
                if (data.transform != null) {    
                    scale.set(data.transform.scaleX, data.transform.scaleY);
                    updateHitbox();
                }

                if (data.angle != null)
                    angle = data.angle;

            case "solid": 
                makeSolid(data.dimensions.width, data.dimensions.height, FlxColor.WHITE);
                immovable = true;

                if (data.color != null)
                    color = FlxColor.fromRGB(data.color.r, data.color.g, data.color.b);
                
                if (data.angle != null)
                    angle = data.angle;

                visible = isHitbox = (data.isHitbox == true);
                visible = (data.visible == true);
                trace(isHitbox);

        }
    }
}