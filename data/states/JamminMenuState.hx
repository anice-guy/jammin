// modified copy of https://github.com/CodenameCrew/CodenameEngine/blob/main/source/funkin/menus/MainMenuState.hx
// mouse controls taken and modified from https://github.com/ShadowMario/FNF-PsychEngine/blob/main/source/states/MainMenuState.hx

import funkin.backend.utils.DiscordUtil;
import funkin.backend.system.Controls.Control;
import funkin.menus.credits.CreditsMain;
import funkin.editors.EditorPicker;
import funkin.menus.ModSwitchMenu;
import funkin.backend.FunkinText;
import funkin.options.OptionsMenu;
import flixel.effects.FlxFlicker;
import flixel.FlxState;
import flixel.FlxObject;
import funkin.backend.assets.ModsFolder;
import lime.app.Application;
import sys.FileSystem;
import haxe.io.Path;

var curColumn:String = 'center';
var curSelected:Int = 0;

var menuSprites:FlxTypedGroup<FlxSprite>;
var menuOptions:Array<String> = ['story mode', 'freeplay', 'credits'];
var leftOption:String = 'awards';
var rightOption:String = 'options';
var leftItem:FlxSprite;
var rightItem:FlxSprite;

var beat_itemAnim:String;

var camFollow:FlxObject;

function create() {
	DiscordUtil.call("onMenuLoaded", ["Main Menu"]); // for discord rpc
	CoolUtil.playMenuSong();

	camFollow = new FlxObject(0, 0, 1, 1);
	add(camFollow);

	var art:Array = FileSystem.readDirectory(ModsFolder.modsPath + ModsFolder.currentModFolder + '/images/menus/mainmenu/randomArt');
	var bg:FlxSprite = new FlxSprite().loadGraphic(Paths.image('menus/mainMenuBG'));
	var randomArt:FlxSprite = new FlxSprite(1070, -30).loadGraphic(Paths.image('menus/mainmenu/randomArt/' + Path.withoutExtension(art[FlxG.random.int(0, art.length - 1)])));
	randomArt.scale.set(0.35, 0.35);
	randomArt.updateHitbox();
	
	add(randomArt);
	add(bg);

	bg.scale.set(1.05, 1.05);
	bg.updateHitbox();
	bg.screenCenter(0x01);
	bg.x += FlxG.width * 0.025;
	bg.antialiasing = true;

	menuSprites = new FlxTypedGroup();
	add(menuSprites);

	for (i=>option in menuOptions) {
		var menuItem:FlxSprite = new FlxSprite(0, (bg.y + 20) + (i * 220));
		menuItem.frames = Paths.getFrames('menus/mainmenu/' + option);
		//vendie fucked up :v
		if (option == 'story mode') {
			menuItem.animation.addByIndices('idle', option + " basic", [13,12,11,10,9,8,7,6,5,4,3,2,1], '', 24, false);
			menuItem.animation.addByIndices('selected', option + " white", [14,13,12,11,10,9,8,7,6,5,4,3,2,1], '', 24, false); 
		} else {
			menuItem.animation.addByPrefix('idle', option + " basic", 24);
			menuItem.animation.addByPrefix('selected', option + " white", 24);
		}
		menuItem.animation.play('idle');
		menuItem.screenCenter(0x01);
		menuItem.x += FlxG.width * 0.025;
		menuSprites.add(menuItem);
		menuItem.antialiasing = true;
	}

	leftItem = new FlxSprite(-10, 400);
	leftItem.frames = Paths.getFrames('menus/mainmenu/' + leftOption);
	leftItem.animation.addByPrefix('idle', leftOption + " basic", 24);
	leftItem.animation.addByPrefix('selected', leftOption + " white", 24);
	leftItem.animation.play('selected');
	menuSprites.add(leftItem);
	leftItem.antialiasing = true;

	rightItem = new FlxSprite(980, 400);
	rightItem.frames = Paths.getFrames('menus/mainmenu/' + rightOption);
	rightItem.animation.addByPrefix('idle', rightOption + " basic", 24);
	rightItem.animation.addByPrefix('selected', rightOption + " white", 24);
	rightItem.animation.play('selected');
	menuSprites.add(rightItem);
	rightItem.antialiasing = true;

	FlxG.camera.follow(camFollow, null, 0.06);
	FlxG.mouse.visible = true;

	var versionText:FunkinText = new FunkinText(5, FlxG.height - 2, 0, '[' + controls.getKeyName(Control.SWITCHMOD) + '] Open Mods menu\n');
	versionText.y -= versionText.height;
	versionText.scrollFactor.set();
	add(versionText);

	changeItem();
}

var selectedSomethin:Bool = false;
function update(elapsed:Float) {
	if (FlxG.sound.music.volume < 0.8)
		FlxG.sound.music.volume += 0.5 * elapsed;

	camFollow.screenCenter();
    camFollow.y += FlxG.mouse.screenY * 0.05;
    camFollow.x += FlxG.mouse.screenX * 0.05;

	FlxG.camera.zoom = lerp(FlxG.camera.zoom, 1, 0.05);

	if (!selectedSomethin) {
		if (FlxG.keys.justPressed.SEVEN) {
			persistentUpdate = false;
			persistentDraw = true;
			openSubState(new EditorPicker());
		}

		if (FlxG.keys.justPressed.T)
			FlxG.switchState(new ModState('OpenWorldTest'));

		var allowMouse:Bool = true;
		var selectedItem:FlxSprite;
		if (allowMouse && ((FlxG.mouse.deltaScreenX != 0 && FlxG.mouse.deltaScreenY != 0) || FlxG.mouse.justPressed)) {
			allowMouse = false;
			switch(curColumn) {
				case 'center':
					selectedItem = menuSprites.members[curSelected];
				case 'left':
					selectedItem = leftItem;
				case 'right':
					selectedItem = rightItem;
			}

			if(leftItem != null && FlxG.mouse.overlaps(leftItem)) {
				allowMouse = true;
				if(selectedItem != leftItem) {
					changeItem(0, true, 'left');
				}
			} else if(rightItem != null && FlxG.mouse.overlaps(rightItem)) {
				allowMouse = true;
				if(selectedItem != rightItem) {
					changeItem(0, true, 'right');
				}
			} else {
				var dist:Float = -1;
				var distItem:Int = -1;
				for (i in 0...menuOptions.length) {
					var memb:FlxSprite = menuSprites.members[i];
					if(FlxG.mouse.overlaps(memb)) {
						var distance:Float = Math.sqrt(Math.pow(memb.getGraphicMidpoint().x - FlxG.mouse.screenX, 2) + Math.pow(memb.getGraphicMidpoint().y - FlxG.mouse.screenY, 2));
						if (dist < 0 || distance < dist) {
							dist = distance;
							distItem = i;
							allowMouse = true;
						}
					}
				}

				if (distItem != -1 && selectedItem != menuSprites.members[distItem]) {
					curSelected = distItem;
					changeItem();
				}
			}
		}
		switch(curColumn) {
			case 'center':
				if(controls.LEFT_P && leftOption != null) {
					changeItem(0, true, 'left');
				}
				else if(controls.RIGHT_P && rightOption != null) {
					changeItem(0, true, 'right');
				}

			case 'left':
				if(controls.RIGHT_P) {
					changeItem();
				}

			case 'right':
				if(controls.LEFT_P) {
					changeItem();
				}

		}

		if (controls.UP_P || controls.DOWN_P)
			if (curColumn == 'center')
				changeItem(controls.UP_P ? -1 : 1);

		if (controls.ACCEPT || (FlxG.mouse.justPressed && allowMouse))
			selectItem();

		if (controls.BACK)
			FlxG.switchState(new TitleState());

		if (controls.SWITCHMOD) {
			openSubState(new ModSwitchMenu());
			persistentUpdate = false;
			persistentDraw = true;
		}
	}
}

function measureHit(measure:Int)
	FlxG.camera.zoom += 0.01;

function beatHit(curBeat:Int)
	menuSprites.members[0].animation.play(beat_itemAnim, true);

function selectItem() {
	var item:FlxSprite;
	var option:String;

	switch(curColumn) {
		case 'center':
			option = menuOptions[curSelected];
			item = menuSprites.members[curSelected];

		case 'left':
			option = leftOption;
			item = leftItem;

		case 'right':
			option = rightOption;
			item = rightItem;
	}

	if (option == 'awards') {
		CoolUtil.playMenuSFX(2); // cancel sfx
		FlxG.camera.shake(0.005, 0.1);
		return;
	}

	selectedSomethin = true;
	CoolUtil.playMenuSFX(1); // accept sfx

	FlxFlicker.flicker(item, 1, Options.flashingMenu ? 0.06 : 0.15, false, false, function(flick:FlxFlicker) {
		FlxG.mouse.visible = false;
		switch (option) {
			case 'story mode': FlxG.switchState(new StoryMenuState());
			case 'freeplay': FlxG.switchState(new FreeplayState());
			case 'credits': FlxG.switchState(new CreditsMain());
			case 'options': FlxG.switchState(new OptionsMenu());
		}
	});
}

function changeItem(change:Int = 0, playSound:Bool = true, setColumn:String = 'center') {
	// fuck you hscript
	change ??= 0;
	playSound ??= true;
	setColumn ??= 'center';
	
	curColumn = setColumn;
	curSelected = FlxMath.wrap(curSelected + change, 0, menuOptions.length-1);

	if (playSound)
		CoolUtil.playMenuSFX(0, 0.7); // scroll sfx

	menuSprites.forEach(function(spr:FlxSprite) {
		spr.animation.play('idle', false);

		spr.updateHitbox();
		spr.centerOffsets();
	});

	var selectedItem:FlxSprite;
	switch(curColumn) {
		case 'center':
			selectedItem = menuSprites.members[curSelected];
			if (menuOptions[curSelected] == 'story mode') beat_itemAnim = 'selected'; else beat_itemAnim = 'idle';
		case 'left':
			selectedItem = leftItem;
			beat_itemAnim = 'idle';
		case 'right':
			selectedItem = rightItem;
			beat_itemAnim = 'idle';
	}

	selectedItem.animation.play('selected', false);
	selectedItem.updateHitbox();
	selectedItem.centerOffsets();
}