import flixel.FlxBasic;
//import flixel.group.FlxTypedGroup;
import flixel.math.FlxMath;
import flixel.math.FlxRect;
import flixel.system.FlxAssets;
import flixel.text.FlxText;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import haxe.io.Bytes;
import haxe.ds.IntMap;
import openfl.display.BitmapData;
import nds.PaletteSprite;

// wow ngl, this code kinda sucks ass, ill prob have to redo a lot
// though itll be in new classes so i dont have to change a bunch of existing code

class ButtonGroup extends FlxBasic {
	// format for path:
	// byte 1: x and y position to go to when going left and up
	// byte 2: x and y position to go to when going right and down
	// byte 3: what button this grid space corresponds to
	public var grid:Array;
	public var position = {x: 0, y: 0};
	public var cursorGroup:Array;
	public var tweens:Array<FlxTween>;
	public var movable:Bool;
	public var cursors:Bool;

    public var members:Array = [];

    public function add(o:Dynamic) {
        members.push(o);
    }

    public function remove(o:Dynamic) {
        members.remove(o);
    }

	public override function new(MaxSize:Int = 0, StartPos, Cursor:PaletteSprite, Pathing:String, Buttons:Array<Button>, GridSize) {
		super(MaxSize);
		if (Pathing != null && Buttons != null && GridSize != null) {
			parseGrid(Pathing, Buttons, GridSize);
		}
		cursorGroup = {
			topleft: null,
			topright: null,
			bottomright: null,
			bottomleft: null
		};
		tweens = [];
		position = StartPos;
		cursors = false;
		if (Cursor != null) {
			setUpCursor(Cursor);
			cursors = true;
		}
		movable = true;
	}

	public function parseGrid(Pathing:String, Buttons:Array<Button>, GridSize):Void {
		for (button in Buttons) {
			add(button);
		}
		grid = [];
		var data = Bytes.ofHex(Pathing).getData();
		for (y in 0...Std.int(GridSize.y)) {
			for (x in 0...Std.int(GridSize.x)) {
				var currData = data.splice(0, 3);
				if (currData[2] != 0xFF) {
					var combo = {button: null, pathing: null};
					combo.button = Buttons[currData[2]];
					var pathing = {
						left: null,
						up: null,
						right: null,
						down: null
					};
					for (i in 0...2) {
						var temp = currData[i];
						for (j in 0...2) {
							var temp2 = temp & 0x0F;
							var val = null;
							if (temp2 != 0x0F) {
								val = {x: 0, y: 0};
								val.y = temp2 & 0x3;
								temp2 >>= 2;
								val.x = temp2 & 0x3;
							}
							switch (i * 2 + j) {
								case 0:
									pathing.up = val;
								case 1:
									pathing.left = val;
								case 2:
									pathing.down = val;
								case 3:
									pathing.right = val;
							}
							temp >>= 4;
						}
					}
					combo.pathing = pathing;
					grid[x << 8 | y] = combo;
				}
			}
		}
	}

	public function setUpCursor(sprite:PaletteSprite):Void {
		var temp2 = grid[Std.int(position.x) << 8 | Std.int(position.y)].button;
		var offset = {x: Std.int(sprite.width / 2), y: Std.int(sprite.height / 2)};
		sprite.antialiasing = false;
		sprite.x = temp2.x - offset.x + temp2.cursorOffsets[0] + 2;
		sprite.y = temp2.y - offset.y + temp2.cursorOffsets[1] + 3;
		add(sprite);
		cursorGroup.topleft = sprite;
		var temp:PaletteSprite;
		var temp3:PaletteSprite;
		var temp4:PaletteSprite;
		temp = new PaletteSprite();
		temp.loadGraphicFromSprite(sprite);
		temp.cameras = sprite.cameras;
		temp.antialiasing = false;
		temp.angle = 90;
		temp.x = temp2.width + temp2.x - offset.x + temp2.cursorOffsets[2] - 4;
		temp.y = temp2.y - offset.y + temp2.cursorOffsets[3] + 3;
		add(temp);
		cursorGroup.topright = temp;
		temp3 = new PaletteSprite();
		temp3.loadGraphicFromSprite(sprite);
		temp3.cameras = sprite.cameras;
		temp3.antialiasing = false;
		temp3.angle = 180;
		temp3.x = temp2.width + temp2.x - offset.x + temp2.cursorOffsets[4] - 4;
		temp3.y = temp2.height + temp2.y - offset.y + temp2.cursorOffsets[5] - 4;
		add(temp3);
		cursorGroup.bottomright = temp3;
		temp4 = new PaletteSprite();
		temp4.loadGraphicFromSprite(sprite);
		temp4.cameras = sprite.cameras;
		temp4.antialiasing = false;
		temp4.angle = 270;
		temp4.x = temp2.x - offset.x + temp2.cursorOffsets[6] + 2;
		temp4.y = temp2.height + temp2.y - offset.y + temp2.cursorOffsets[7] - 4;
		add(temp4);
		cursorGroup.bottomleft = temp4;
	}

	public function move(direction:Int):Void {
		if (!movable) {
			return;
		}
		var current:Pathing = grid[Std.int(position.x) << 8 | Std.int(position.y)].pathing;
		var moveTo = null;
		switch direction {
			case 0:
				moveTo = current.left;
			case 1:
				moveTo = current.up;
			case 2:
				moveTo = current.right;
			case 3:
				moveTo = current.down;
		}
		if (moveTo == null) {
			return;
		}
		for (tween in tweens) {
			tween.cancel();
			tween.destroy();
		}
		tweens.resize(0);
		position = moveTo;
		var temp:Button = grid[Std.int(position.x) << 8 | Std.int(position.y)].button;
		var offset = {x: Std.int(cursorGroup.topleft.width / 2), y: Std.int(cursorGroup.topleft.height / 2)};
		if (cursors) {
			tweens.push(FlxTween.tween(cursorGroup.topleft,
				{x: temp.x - offset.x + temp.cursorOffsets[0] + 2, y: temp.y - offset.y + temp.cursorOffsets[1] + 3}, 0.33, {ease: FlxEase.cubeOut}));
			tweens.push(FlxTween.tween(cursorGroup.topright,
				{x: temp.width + temp.x - offset.x + temp.cursorOffsets[2] - 4, y: temp.y - offset.y + temp.cursorOffsets[3] + 3}, 0.33,
				{ease: FlxEase.cubeOut}));
			tweens.push(FlxTween.tween(cursorGroup.bottomright, {x: temp.width + temp.x - offset.x + temp.cursorOffsets[4] - 4,
				y: temp.height
				+ temp.y
				- offset.y
				+ temp.cursorOffsets[5]
				- 4}, 0.33, {ease: FlxEase.cubeOut}));
			tweens.push(FlxTween.tween(cursorGroup.bottomleft,
				{x: temp.x - offset.x + temp.cursorOffsets[6] + 2, y: temp.height + temp.y - offset.y + temp.cursorOffsets[7] - 4}, 0.33,
				{ease: FlxEase.cubeOut}));
		}
	}

	override public function update(elapsed:Float) {
        for (o in members) if (o is FlxBasic) o.update(elapsed);
		super.update(elapsed);
	}
}