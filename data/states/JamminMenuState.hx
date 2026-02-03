// modified copy of https://github.com/CodenameCrew/CodenameEngine/blob/main/source/funkin/menus/MainMenuState.hx
// mouse controls taken and modified from https://github.com/ShadowMario/FNF-PsychEngine/blob/main/source/states/MainMenuState.hx

import funkin.backend.utils.DiscordUtil;
import funkin.backend.system.Controls.Control;
import funkin.menus.credits.CreditsMain;
import funkin.editors.EditorPicker;
import funkin.menus.ModSwitchMenu;
import funkin.options.OptionsMenu;
import flixel.effects.FlxFlicker;
import flixel.FlxObject;
import funkin.backend.assets.ModsFolder;
import sys.FileSystem;
import haxe.io.Path;

var curColumn:String = 'center';
var curSelected:Int = 0;

var menuSprites:FlxTypedGroup<FunkinSprite>;
var menuOptions:Array<String> = ['story mode', 'freeplay', 'credits'];
var leftOption:String = 'awards';
var rightOption:String = 'options';
var leftItem:FunkinSprite;
var rightItem:FunkinSprite;

var camFollow:FlxObject;

function create() {
	DiscordUtil.call("onMenuLoaded", ["Main Menu"]);
	CoolUtil.playMenuSong();

	camFollow = new FlxObject(0, 0, 1, 1);
	add(camFollow);
	
	var bg = new FunkinSprite(0, 0, Paths.image('menus/mainMenuBG'));
	bg.scale.set(1.05, 1.05);
	bg.updateHitbox();
	bg.screenCenter(FlxAxes.X);
	bg.x += FlxG.width * 0.025;
	bg.antialiasing = true;
	add(bg);

	var folder:String = '/menus/mainmenu/randomArt/';
	var artImages:Array = [];
	
	// this is kinda overcomplicated but idc
	// filter out any other files that doesnt end on png, jpg or bmp
	for (file in FileSystem.readDirectory(Paths.getAssetsRoot() + '/images' + folder)) {
		var ext = Path.extension(file);
		var name = Path.withoutExtension(file);
		if (ext == 'jpg' || ext == 'png' || ext == 'bmp') artImages.push([name, ext]);
	}
	
	// actually make the art sprite lolz
	var random:Int = FlxG.random.int(0, artImages.length - 1);
	var artImage = new FunkinSprite(0, 0, Paths.image(folder + artImages[random][0], null, false, artImages[random][1]));
	artImage.setGraphicSize(275);
	artImage.updateHitbox();
	artImage.antialiasing = true;
	artImage.x = bg.x + bg.width - artImage.width;
	artImage.y = ((bg.y + 405) / 2) - (artImage.height / 2);
	insert(members.indexOf(bg), artImage);
	
	menuSprites = new FlxTypedGroup();
	add(menuSprites);

	for (i=>option in menuOptions) {
		var menuItem = new FunkinSprite(0, (bg.y + 20) + (i * 220), Paths.image('menus/mainmenu/' + option));
		//vendie fucked up :v
		if (option == 'story mode') {
			menuItem.addAnim('idle', option + " basic", 24, false, true, [13,12,11,10,9,8,7,6,5,4,3,2,1]);
			menuItem.addAnim('selected', option + " white", 24, false, true, [14,13,12,11,10,9,8,7,6,5,4,3,2,1]); 
		} else {
			menuItem.addAnim('idle', option + " basic", 24, true);
			menuItem.addAnim('selected', option + " white", 24, true);
		}
		menuItem.playAnim('idle');
		menuItem.screenCenter(FlxAxes.X);
		menuItem.x += FlxG.width * 0.025;
		menuSprites.add(menuItem);
		menuItem.antialiasing = true;
	}

	leftItem = new FunkinSprite(-10, 400, Paths.image('menus/mainmenu/' + leftOption));
	leftItem.addAnim('idle', leftOption + " basic", 24, true);
	leftItem.addAnim('selected', leftOption + " white", 24, true);
	leftItem.playAnim('selected');
	menuSprites.add(leftItem);
	leftItem.antialiasing = true;

	rightItem = new FunkinSprite(980, 400, Paths.image('menus/mainmenu/' + rightOption));
	rightItem.addAnim('idle', rightOption + " basic", 24, true);
	rightItem.addAnim('selected', rightOption + " white", 24, true);
	rightItem.playAnim('selected');
	menuSprites.add(rightItem);
	rightItem.antialiasing = true;

	FlxG.camera.follow(camFollow, null, 0.06);
	FlxG.mouse.visible = true;

	var versionText:FunkinText = new FunkinText(5, FlxG.height - 2, 0, '[' + controls.getKeyName(Control.SWITCHMOD) + '] Open Mods menu');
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

		// hi i give up for now
		//if (FlxG.keys.justPressed.T)
			//FlxG.switchState(new ModState('OPW'));
		
		if (FlxG.keys.justPressed.N)
			FlxG.switchState(new ModState('DSBiosState'));

		var allowMouse:Bool = true;
		var selectedItem:FunkinSprite;
		if (allowMouse && (FlxG.mouse.justMoved || FlxG.mouse.justPressed)) {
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
				if(selectedItem != leftItem) changeItem(0, true, 'left');
			} else if(rightItem != null && FlxG.mouse.overlaps(rightItem)) {
				allowMouse = true;
				if(selectedItem != rightItem) changeItem(0, true, 'right');
			} else {
				var dist:Float = -1;
				var distItem:Int = -1;
				for (i in 0...menuOptions.length) {
					var memb:FunkinSprite = menuSprites.members[i];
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
				if(controls.LEFT_P && leftOption != null)
					changeItem(0, true, 'left');
				else if(controls.RIGHT_P && rightOption != null)
					changeItem(0, true, 'right');

			case 'left':
				if(controls.RIGHT_P)
					changeItem();

			case 'right':
				if(controls.LEFT_P)
					changeItem();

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
	menuSprites.members[0].playAnim(storyModeBop ? 'selected' : 'idle', true);

function selectItem() {
	var item:FunkinSprite;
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

var storyModeBop:Bool;
function changeItem(change:Int = 0, playSound:Bool = true, setColumn:String = 'center') {
	// fuck you hscript
	change ??= 0;
	playSound ??= true;
	setColumn ??= 'center';
	
	curColumn = setColumn;
	curSelected = FlxMath.wrap(curSelected + change, 0, menuOptions.length-1);

	if (playSound)
		CoolUtil.playMenuSFX(0, 0.7); // scroll sfx

	menuSprites.forEach(function(spr:FunkinSprite) {
		spr.playAnim('idle', false, null, false, menuSprites.members['story mode'] == spr ? 7 : 0);

		spr.updateHitbox();
	});

	var selectedItem:FunkinSprite;
	switch(curColumn) {
		case 'center':
			selectedItem = menuSprites.members[curSelected];
		case 'left':
			selectedItem = leftItem;
		case 'right':
			selectedItem = rightItem;
	}
	storyModeBop = curColumn == 'left' || 'right' ? false : (menuOptions[curSelected] == 'story mode' ? true : false);

	selectedItem.playAnim('selected', false, null, false, menuOptions[curSelected] == 'story mode' ? 7 : 0);
	selectedItem.updateHitbox();
}