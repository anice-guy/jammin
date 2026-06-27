import openfl.display.BitmapData;

class PaletteText extends FlxText {
	public var hasPalette:Bool = true;

	public inline function setPalette(palette:BitmapData, index:Int) {
		color = palette.getPixel32(0, index);
	}
}
