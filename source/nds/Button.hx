import flixel.group.FlxTypedGroup;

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
	public var pressedSound:String;
	public var pressable:Bool;
	public var state:ButtonState;
	public var cursorOffsets:Array<Int>;
	public var extraData:Dynamic;

	override public function new(X:Null<Float> = 0, Y:Null<Float> = 0, normal:String, ?pressed:String, ?mouseAway:String, ?pressedSound:String = 'select', instant:Bool = false, pressable:Bool = true) {
		pressedSound ??= Paths.sound('bios/select');
		
		this.pressedSound = pressedSound;
		this.pressable = pressable;
		super(X, Y);
		cursorOffsets = [0, 0, 0, 0, 0, 0, 0, 0];
		state = instant ? ButtonState.Instant : ButtonState.Normal;
		
		if (mouseAway != null) {
			this.mouseAway = new FlxSprite().loadGraphic(mouseAway);
		}

		if (pressed != null) {
			this.pressed = new FlxSprite().loadGraphic(pressed);
		}

		this.normal = new FlxSprite().loadGraphic(normal);
		pixels = this.normal.pixels;
	}

	function click() {
		if (pressedSound != '' || pressedSound != null)
			FlxG.sound.play(pressedSound);
		trace(pressedSound);
		onClick(this);
	}

	override public function update(elapsed:Float):Void {
		if (pressable) {
			switch (state) {
				case ButtonState.Instant:
					if (overlapsPoint(FlxG.mouse.getPositionInCameraView(camera), false, camera) && FlxG.mouse.justPressed) {
						click();
						if (pressed != null) pixels = pressed.pixels;
					} else if (pressed != null) pixels = normal.pixels;
				case ButtonState.Normal:
					if (isMouseHovering() && FlxG.mouse.pressed) {
						pixels = pressed.pixels;
						state = ButtonState.Held;
					}
				case ButtonState.Held:
					if (isMouseHovering()) {
						pixels = pressed.pixels;
					} else {
						pixels = mouseAway.pixels;
					}

					if (FlxG.mouse.justReleased) {
						pixels = normal.pixels;
						state = ButtonState.Normal;
						if (isMouseHovering()) click();
					}
			}
		}
		super.update(elapsed);
	}

	public function isMouseHovering()
		return overlapsPoint(FlxG.mouse.getPositionInCameraView(camera), false, camera);
	
}
