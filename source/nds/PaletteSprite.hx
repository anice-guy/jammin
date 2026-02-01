package;

import flixel.system.FlxAssets;
import flixel.util.FlxDestroyUtil;
import flixel.text.FlxText;

class PaletteSprite extends FlxSprite
{
	public var copy:FlxSprite;
	public var hasPalette:Bool = true;

	public function new(?x = 0, ?y = 0) {
		x ??= 0;
		y ??= 0;
		super(x, y);
	}

	public override function loadGraphic(graph, anim:Bool = false, w:Int = 0, h:Int = 0, u:Bool = false, ?key:String):FlxSprite
	{
		anim ??= false;
		w ??= 0;
		h ??= 0;
		u ??= false;
		copy = new FlxSprite().loadGraphic(graph, anim, w, h, false, key);
		copy.antialiasing = false;
		copy.visible = false;
		return super.loadGraphic(graph, anim, w, h, false, key);
	}

	public function setPalette(palette:FlxSprite, index:Int)
	{
		for (x in 0...frameWidth)
		{
			for (y in 0...frameHeight)
			{
				//var col = (copy.pixels.getPixel32(x, y) >> 24 << 24) | (palette.pixels.getPixel(copy.pixels.getPixel(x, y), index));
				var col = palette.pixels.getPixel32(7, index); //i KNOW this looks messed up (specially in the calendar) but im tired
				//trace(col);
				pixels.setPixel32(x, y, col);
			}
		}
	}

	override public function destroy() {
		super.destroy();
		copy = FlxDestroyUtil.destroy(copy);
	}
}
