import openfl.display.BitmapData;
import flixel.util.FlxDestroyUtil;

class PaletteSprite extends FlxSprite {
	public var copy:FlxSprite;
	public var hasPalette:Bool = true;

	public function new(?x = 0, ?y = 0) {
		x ??= 0;
		y ??= 0;
		super(x, y);
		copy = new FlxSprite();
		copy.antialiasing = false;
		copy.visible = false;
	}

	public override function loadGraphic(graph, anim:Bool = false, w:Int = 0, h:Int = 0, u:Bool = false, ?key:String) {
		anim ??= false;
		w ??= 0;
		h ??= 0;
		u ??= false;
		copy.loadGraphic(graph, anim, w, h, true, key);
		return super.loadGraphic(graph, anim, w, h, true, key);
	}

	public function setPalette(palette:BitmapData, index:Int) {
		for (x in 0...frameWidth) {
			for (y in 0...frameHeight) {
				pixels.setPixel32(x, y, 
					(copy.pixels.getPixel32(x, y) >> 24 << 24) | 
					(palette.getPixel(copy.pixels.getPixel(x, y), index))
				);
			}
		}
	}

	override public function destroy() {
		super.destroy();
		copy = FlxDestroyUtil.destroy(copy);
	}
}
