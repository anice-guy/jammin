package;

import flixel.system.FlxAssets;
import flixel.text.FlxText;

class PaletteText extends FlxText
{
	public var hasPalette:Bool = true;

	public inline function setPalette(palette:FlxSprite, index:Int)
	{
		color = palette.pixels.getPixel32(0, index);
	}
}
