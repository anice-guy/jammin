import flixel.FlxBasic;
import flixel.group.FlxTypedGroup;
import flixel.math.FlxMath;
import flixel.math.FlxPoint;
import flixel.math.FlxRect;
import flixel.system.FlxAssets;
import flixel.text.FlxText;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import haxe.io.Bytes;
import openfl.display.BitmapData;

enum ButtonState {
	Normal;
	Held;
	Instant;
}



class Button extends FlxSprite {
	public var normal:FlxSprite;
	public var pressed:FlxSprite;
	public var mouseAway:FlxSprite;
	public var onClick:Button->Void;
	public var pressable:Bool;
	public var state:ButtonState;
	public var cursorOffsets:Array<Int>;

	override public function new(X:Null<Float> = 0, Y:Null<Float> = 0, normal:String, ?pressed:String, ?mouseAway:String,
			instant:Bool = false, pressable:Bool = true) {
		this.pressable = pressable;
		super(X, Y);
		cursorOffsets = [0, 0, 0, 0, 0, 0, 0, 0];
		state = ButtonState.Instant;
		if (!instant) {
			state = ButtonState.Normal;
		}
		if (mouseAway != null) {
			this.mouseAway = new FlxSprite().loadGraphic(mouseAway);
		}
		if (pressed != null) {
			this.pressed = new FlxSprite().loadGraphic(pressed);
		}
		this.normal = new FlxSprite().loadGraphic(normal);
		pixels = this.normal.pixels;
	}

	override public function update(elapsed:Float):Void {
		if (pressable) {
			switch (state) {
				case ButtonState.Instant:
					if (checkForPress()) {
						onClick(this);
					}
					if (pressed != null) {
						if (FlxG.mouse.pressed && overlapsPoint(FlxG.mouse.getPositionInCameraView(cameras[0]), false, cameras[0])) {
							pixels = pressed.pixels;
						}
						else {
							pixels = normal.pixels;
						}
					}
				case ButtonState.Normal:
					if (checkForPress()) {
						pixels = pressed.pixels;
						state = ButtonState.Held;
					}
				case ButtonState.Held:
					var overlaps:Bool = overlapsPoint(FlxG.mouse.getPositionInCameraView(cameras[0]), false, cameras[0]);
					if (overlaps) {
						pixels = pressed.pixels;
					}
					else {
						pixels = mouseAway.pixels;
					}
					if (FlxG.mouse.justReleased) {
						pixels = normal.pixels;
						state = ButtonState.Normal;
						if (overlaps) {
							onClick(this);
						}
					}
			}
		}
		super.update(elapsed);
	}

	public function checkForPress():Bool {
		if (FlxG.mouse.justPressed) {
			if (overlapsPoint(FlxG.mouse.getPositionInCameraView(cameras[0]), false, cameras[0])) {
				return true;
			}
		}
		return false;
	}
}

/*//* DONE!: make a better cursor class and a button class that works with it
class ButtonExt extends Button {
	public var left:ButtonExt;
	public var right:ButtonExt;
	public var up:ButtonExt;
	public var down:ButtonExt;

	public var onSelected:CursorExt->Void;
}

class CursorExt extends FlxSprite {
	public var currButton:ButtonExt;

	override public function update(elapsed:Float) {
		if (FlxG.keys.justPressed.LEFT) {
			if (currButton.left != null) {
				currButton = currButton.left;
				if (currButton.onSelected != null) {
					currButton.onSelected(this);
				}
			}
		}
		else if (FlxG.keys.justPressed.RIGHT) {
			if (currButton.right != null) {
				currButton = currButton.right;
				if (currButton.onSelected != null) {
					currButton.onSelected(this);
				}
			}
		}
		else if (FlxG.keys.justPressed.UP) {
			if (currButton.up != null) {
				currButton = currButton.up;
				if (currButton.onSelected != null) {
					currButton.onSelected(this);
				}
			}
		}
		else if (FlxG.keys.justPressed.DOWN) {
			if (currButton.down != null) {
				currButton = currButton.down;
				if (currButton.onSelected != null) {
					currButton.onSelected(this);
				}
			}
		}
		super.update(elapsed);
	}
}

// TODO: make keyboard just fucking do it jesus fuck lazy ass
// TODO: make text length unhardcoded
// TODO: i do actually have to add backspace space shift and caps
// this doesnt extend ButtonGroup or NewButtonGroup because no fuck off
class Keyboard extends FlxTypedGroup {
	// universal vars
	public var isActive:Bool;
	public var font:String;
	public var fontSize:Int;
	public var fontColor:FlxColor;

	// keyboard vars
	public var buttons:FlxTypedGroup<Button>;
	public var normalText:FlxTypedGroup<FlxText>;
	public var shiftText:FlxTypedGroup<FlxText>;
	public var capsText:FlxTypedGroup<FlxText>;
	public var normal:Bool;
	public var shift:Bool;
	public var caps:Bool;

	// text display vars
	public var displayCursor:FlxSprite;
	public var displayCursorPos:Int;
	public var displayGroup:FlxTypedGroup<FlxSprite>;
	public var displayText:FlxTypedGroup<FlxText>;
	public var textOffset:FlxPoint;
	public var typed:String;

	// hehe i dont need to specify width or height wooo hardcoding
	// unfortunately, i still need to specify a shit ton
	public function new(cam:FlxCamera, x:Int, y:Int, font:String, fontSize:Int, fontColor:FlxColor, charset:String, charsetCaps:String, charsetShift:String,
			offset:Bool, unpressed:FlxGraphicAsset, pressed:FlxGraphicAsset, mouseAway:FlxGraphicAsset, instant:Bool, cursor:FlxSprite,
			backing:FlxGraphicAsset, cursor2:FlxGraphicAsset, x2:Int, y2:Int, offsetX:Int, offsetY:Int, repeatDelay:Float, repeatPeriod:Float) {
		super();
		camera = cam;

		// things that affect both
		this.font = font;
		this.fontSize = fontSize;
		this.fontColor = fontColor;

		// keyboard setup
		// TODO: add code you dumbass
		buttons = new FlxTypedGroup<Button>();
		add(buttons);

		normalText = new FlxTypedGroup<FlxText>();
		add(normalText);
		normal = true;

		shiftText = new FlxTypedGroup<FlxText>();
		add(shiftText);
		shift = false;

		capsText = new FlxTypedGroup<FlxText>();
		add(capsText);
		caps = false;

		// text display vars
		textOffset = new FlxPoint(offsetX, offsetY);
		typed = "";

		if (!offset) {
			for (i in 0...charset.length) {
				var temp:Button = new Button(0, 0, unpressed, pressed, mouseAway, instant, true);
				temp.antialiasing = false;
				temp.cameras = [cam];
				temp.x = x + (temp.width + 1) * (i % 11);
				temp.y = y + (temp.height + 1) * Math.floor(i / 11);
				temp.onClick = function(b:Button) {
					addCharacter(charset.charAt(i));
				};
				buttons.add(temp);

				var temp2:FlxText = new FlxText(0, 0, 0, charset.charAt(i));
				temp2.antialiasing = false;
				temp2.setFormat(font, fontSize, fontColor);
				centerTextOnRect(temp2, new FlxRect(temp.x, temp.y, temp.width, temp.height));
				normalText.add(temp2);
			}
		}
		else {
			trace("fuck you thats what");
		}

		// text display setup
		// backing setup
		displayGroup = new FlxTypedGroup<FlxSprite>();
		add(displayGroup);

		for (i in 0...10) {
			var temp:FlxSprite = new FlxSprite(0, y2).loadGraphic(backing);
			temp.antialiasing = false;
			temp.x = x2 + i * temp.width;
			displayGroup.add(temp);
		}

		// cursor that shows on the text display
		displayCursor = new FlxSprite(x2, y2).loadGraphic(cursor2);
		displayCursor.antialiasing = false;
		add(displayCursor);
		displayCursorPos = 0;

		// this group holds the text and needs to go over the cursor
		displayText = new FlxTypedGroup<FlxText>();
		add(displayText);
	}

	public function addCharacter(char:String):Void {
		var ref:FlxSprite = displayGroup.members[displayCursorPos];

		var temp:FlxText = new FlxText(0, 0, 0, char);
		temp.antialiasing = false;
		temp.setFormat(font, fontSize, fontColor);
		centerTextOnRect(temp, new FlxRect(ref.x, ref.y, ref.width, ref.height));

		if (displayText.length == 10) {
			removeCharacter();
			displayText.add(temp);
		}
		else if (displayText.length == 9) {
			displayText.add(temp);
		}
		else {
			displayText.add(temp);
			displayCursorPos++;
			displayCursor.x += displayCursor.width;
		}

		typed = typed + char;
		trace(typed);
	}

	public function removeCharacter():Void {
		if (displayCursorPos == 0) {
			return;
		}
		displayText.remove(displayText.members[displayText.length - 1], true).destroy();
		if (displayText.length != 9) {
			displayCursorPos--;
			displayCursor.x -= displayCursor.width;
		}
		typed = typed.substr(0, typed.length - 1);
		trace(typed);
	}

	private function centerTextOnRect(text:FlxText, rect:FlxRect):Void {
		text.x = rect.left + (rect.width - text.width) / 2 + textOffset.x;
		text.y = rect.top + (rect.height - text.height) / 2 + textOffset.y;
	}
}
*/
