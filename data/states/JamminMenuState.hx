// mouse code kinda taken from https://github.com/ShadowMario/FNF-PsychEngine/blob/main/source/states/MainMenuState.hx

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

var allSprGrp:FlxTypedGroup<FunkinSprite>;
var leftSprGrp:FlxTypedGroup<FunkinSprite>;
var centerSprGrp:FlxTypedGroup<FunkinSprite>;
var rightSprGrp:FlxTypedGroup<FunkinSprite>;

var leftColumn = { curSel: 0, entries: [{ name: 'awards', pos: { x: 0, y: 400 } }, { name: 'ds menu', pos: { x: 50, y: 310 } }]};
var centerColumn = { curSel: 0, entries: [{ name: 'story mode', pos: { x: 0, y: 20 } }, { name: 'freeplay', pos: { x: 0, y: 240 } }, { name: 'credits', pos: { x: 0, y: 460 } }] };
var rightColumn = { curSel: 0, entries: [{ name: 'options', pos: { x: 980, y: 400 } }] };

var curColumn = centerColumn;
var curColumnName:String = 'center';
var camFollow:FlxObject;
var camZoom:Float = 1;
var camOffsetMult:Float = 1;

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
	
	leftSprGrp = new FlxTypedGroup();
	add(leftSprGrp);

	centerSprGrp = new FlxTypedGroup();
	add(centerSprGrp);

	rightSprGrp = new FlxTypedGroup();
	add(rightSprGrp);

	allSprGrp = new FlxTypedGroup();

	for (i => option in leftColumn.entries) {
		var item = new FunkinSprite(option.pos.x, option.pos.y, Paths.image('menus/mainmenu/' + option.name));
		item.addAnim('idle', option.name + " basic", 24, true);
		item.addAnim('selected', option.name + " white", 24, true);
		item.playAnim('idle');
		leftSprGrp.add(item);
		allSprGrp.add(item);
		item.antialiasing = true;
		item.extra.set('columnName', 'left'); // SCREAM IF YOU LOVE FUNKINSPRITE
		item.extra.set('idInColumn', i);
	}

	for (i=>option in centerColumn.entries) {
		var item = new FunkinSprite(0, option.pos.y, Paths.image('menus/mainmenu/' + option.name));
		//vendie fucked up :v
		if (option.name == 'story mode') {
			item.addAnim('idle', option.name + " basic", 24, false, true, [13,12,11,10,9,8,7,6,5,4,3,2,1]);
			item.addAnim('selected', option.name + " white", 24, false, true, [14,13,12,11,10,9,8,7,6,5,4,3,2,1]); 
		} else {
			item.addAnim('idle', option.name + " basic", 24, true);
			item.addAnim('selected', option.name + " white", 24, true);
		}
		item.playAnim('idle');
		item.screenCenter(FlxAxes.X);
		item.x += FlxG.width * 0.025;
		centerSprGrp.add(item);
		allSprGrp.add(item);
		item.antialiasing = true;
		item.extra.set('columnName', 'center');
		item.extra.set('idInColumn', i);
	}

	for (i => option in rightColumn.entries) {
		var item = new FunkinSprite(option.pos.x, option.pos.y, Paths.image('menus/mainmenu/' + option.name));
		item.addAnim('idle', option.name + " basic", 24, true);
		item.addAnim('selected', option.name + " white", 24, true);
		item.playAnim('idle');
		rightSprGrp.add(item);
		allSprGrp.add(item);
		item.antialiasing = true;
		item.extra.set('columnName', 'right');
		item.extra.set('idInColumn', i);
	}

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
    camFollow.y += FlxG.mouse.screenY * 0.05 * camOffsetMult;
    camFollow.x += FlxG.mouse.screenX * 0.05 * camOffsetMult;

	FlxG.camera.zoom = lerp(FlxG.camera.zoom, camZoom, 0.05);

	if (!selectedSomethin) {
		if (FlxG.keys.justPressed./*SIX */SEVEN) { // eehhehehehehhehuueheuh
			persistentUpdate = false;
			persistentDraw = true;
			openSubState(new EditorPicker());
		}

		// hi i give up for now
		//if (FlxG.keys.justPressed.T)
			//FlxG.switchState(new ModState('OPW'));

		var allowMouse:Bool = true;
		var selectedItem:FunkinSprite;
		if (allowMouse && (FlxG.mouse.justMoved || FlxG.mouse.justPressed)) {
			allowMouse = false;
			selectedItem = switch(curColumnName) {
				case 'center': centerSprGrp.members[curColumn.curSel];
				case 'left': leftSprGrp.members[curColumn.curSel];
				case 'right': rightSprGrp.members[curColumn.curSel];
			}

			
			var dist:Float = -1;
			var distItem:Int = -1;
			var idColumn:Int = -1;
			for (i=>memb in allSprGrp.members) {
				if(FlxG.mouse.overlaps(memb)) {
					var distance:Float = Math.sqrt(Math.pow(memb.getGraphicMidpoint().x - FlxG.mouse.screenX, 2) + Math.pow(memb.getGraphicMidpoint().y - FlxG.mouse.screenY, 2));
					if (dist < 0 || distance < dist) {
						dist = distance;
						distItem = i;
						idColumn = memb.extra.get('idInColumn');
						allowMouse = true;
					}
				}
			}

			var hoveringItem = allSprGrp.members[distItem];
			if (distItem != -1 && selectedItem != hoveringItem)
				changeItem(hoveringItem.extra.get('idInColumn'), true, hoveringItem.extra.get('columnName'), true);
		}
		switch(curColumnName) {
			case 'center':
				if(controls.LEFT_P)
					changeItem(0, true, 'left');
				else if(controls.RIGHT_P)
					changeItem(0, true, 'right');

			case 'left':
				if(controls.RIGHT_P)
					changeItem(0, true, 'center');

			case 'right':
				if(controls.LEFT_P)
					changeItem(0, true, 'center');

		}

		if (controls.UP_P || controls.DOWN_P)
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
	centerSprGrp.members[0].playAnim(storyModeBop ? 'selected' : 'idle', true);

function selectItem() {
	var item:FunkinSprite;
	var option:String;

	option = curColumn.entries[curColumn.curSel].name;
	item = switch(curColumnName) {
		case 'center': centerSprGrp.members[curColumn.curSel];
		case 'left': leftSprGrp.members[curColumn.curSel];
		case 'right': rightSprGrp.members[curColumn.curSel];
	}

	if (option == 'awards') {
		CoolUtil.playMenuSFX(2); // cancel sfx
		FlxG.camera.shake(0.005, 0.1);
		return;
	}

	selectedSomethin = true;
	CoolUtil.playMenuSFX(1); // accept sfx
	//camZoom = 1.1;
	//camOffsetMult = 2; // tried to make it look cool but its ass lmao
	FlxG.camera.zoom += 0.02;

	new FlxTimer().start(1, (_)->{
		switch (option) {
			case 'story mode': FlxG.switchState(new StoryMenuState());
			case 'freeplay': FlxG.switchState(new FreeplayState());
			case 'credits': FlxG.switchState(new CreditsMain());
			case 'options': FlxG.switchState(new OptionsMenu());
			case 'ds menu': FlxG.switchState(new ModState('DSBiosState'));
		}
	});
}

var storyModeBop:Bool;
function changeItem(?change:Int = 0, ?playSound:Bool = true, ?columnName:String, ?setId:Bool) {
	// fuck you hscript
	change ??= 0;
	playSound ??= true;
	setId ??= false;

	if (columnName != null)
		curColumnName = columnName;
	
	curColumn = switch(curColumnName) {
		case 'left': leftColumn;
		case 'center': centerColumn;
		case 'right': rightColumn;
	};
	
	//for mouse controls
	if (setId)
		curColumn.curSel = change;
	else
		curColumn.curSel = FlxMath.wrap(curColumn.curSel + change, 0, curColumn.entries.length-1);

	if (playSound)
		CoolUtil.playMenuSFX(0, 0.7); // scroll sfx

	allSprGrp.forEach(function(spr:FunkinSprite) {
		spr.playAnim('idle');

		spr.updateHitbox();
	});

	var selectedItem:FunkinSprite;
	selectedItem = switch(curColumnName) {
		case 'center': centerSprGrp.members[curColumn.curSel];
		case 'left': leftSprGrp.members[curColumn.curSel];
		case 'right': rightSprGrp.members[curColumn.curSel];
	}

	storyModeBop = curColumnName == 'left' || 'right' ? false : (curColumn.entries[curColumn.curSel]?.name == 'story mode' ? true : false);

	selectedItem.playAnim('selected', false, null, false, curColumn.entries[curColumn.curSel]?.name == 'story mode' ? 7 : 0);
	selectedItem.updateHitbox();
}
