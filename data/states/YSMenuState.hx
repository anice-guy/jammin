import flixel.group.FlxGroup;
import haxe.ds.StringMap;

// based off of YSMenu by Yasu (http://home.usay.jp)

public final fileSystem = [
	"Games" => [
		"__contents__" => [
			["Mario Party DS (E).nds", "32MB"]
		]
	],
	"TTMenu" => [
		"skin" => [
			"__contents__" => [["ass shit here", "13B"]]
		],
		"__contents__" => [
			["extinfo.dat", "145KB"],
			["infolib.dat", "614KB"],
			["language.ini", "729B"],
			["OPTIONS.SYS", "96B"],
			["reset.mse", "52KB"],
			["savlib.dat", "440B"],
			["SOFTRST.SYS", "4B"],
			["system.ank", "256B"],
			["system.fon", "590KB"],
			["system.l2u", "131KB"],
			["system.u2l", "131KB"],
			["ttdldi.dat", "65KB"],
			["TTMENU.SYS", "4GB"], // is this file actually 4 fucking gigabytes??
			["ttpatch.dat", "126KB"],
			["ttreset.dat", "70KB"],
			["ttsystem.ini", "56KB"],
			["USRCHEAT.DAT", "8GB"], // lmao
			["YSMenu.ini", "17KB"],
			["YSMenu1.bmp", "147KB"],
			["YSMenu2.bmp", "147KB"]
		]
	],
	"__contents__" => [
		["TTMENU.DAT", "332KB"],
		["TTMenu.nds", "406KB"],
		["YSMenu.nds", "406KB"]
	]
];

public var currentDirs:Array<Dynamic>;
public var dirHistory;
public var prevDirs:Array<Dynamic>;
public var curFolder:String = '/';
public var prevFolder:String = '/';

public var curSelected:Int = 0;
public var offset:Int = 0;

public var mainCam:FlxCamera;
public var textGroup:FlxTypedGroup;
public var currPath:FlxText;
public var selection:FlxSprite;

function create() {
	FlxG.sound.music.stop();
	FlxG.sound.soundTrayEnabled = false;

	FlxG.scaleMode.width = 256;
    FlxG.scaleMode.height = 384;
	
	mainCam = new FlxCamera();
	mainCam.bgColor = 0xFFBBBBBB;
	FlxG.cameras.add(mainCam);

	selection = new FlxSprite(0, 12).makeGraphic(256, 10, 0xFF0000FF);
	selection.cameras = [mainCam];
	add(selection);

	textGroup = new FlxTypedGroup<FlxText>();
	add(textGroup);

	dirHistory = [];
	currentDirs = getContents();
	createText();
	changeSelection(0);

	var topBar = new FlxSprite().makeGraphic(256, 12, 0xFF000000);
	topBar.cameras = [mainCam];
	for (i in 0...256) topBar.pixels.setPixel32(i, 11, 0xFFEEEEEE);
	add(topBar);

	currPath = new FlxText(-2, -4, 0, "/");
	currPath.setFormat(Paths.font("BIOSNormal.ttf"), 16, FlxColor.WHITE, 'left');
	currPath.cameras = [mainCam];
	currPath.antialiasing = false;
	add(currPath);

	var blocker = new FlxSprite(0, 192).makeGraphic(256, 192, 0xFFBBBBBB);
	blocker.cameras = [mainCam];
	add(blocker);
}

function getContents(?dirName:String = '.', ?folder:String) {
	dirName ??= '.';
	folder ??= curFolder;

	// this sucks ass but i cant think of a better way to do this
	// kittysleeper save us ,,,,,,,,
	var returnFiles:Array = [];
	var root:Array;
	var temp:StringMap;
	var finalDir:Array;

	if (folder == '/') root = fileSystem;
	else root = fileSystem[folder];

	if (dirName == '.') temp = root;
	else temp = root[dirName];

	//trace(temp);

	finalDir = temp['__contents__'];

	if (Std.isOfType(temp, StringMap)) {
		for (name in temp.keys()){
			if (name != "__contents__")
				returnFiles.push([name, null]);
		}
	}

	for (f in finalDir) returnFiles.push(f);

	return returnFiles;
}

// back: true if returning to prev directory
function updateDirectories(?back:Bool = false) {
	back ??= false;

	if(back) {
		var last = dirHistory.pop();
		curFolder = last;
		currentDirs = getContents('.', last);
		trace('dirHistory is now: ' + dirHistory);
		curSelected = 0;
		offset = 0;
	} else {
		prevFolder = curFolder;
		prevDirs = currentDirs;
		var name = currentDirs[curSelected][0];
			currentDirs = getContents(name, curFolder);
			curFolder = name;
			dirHistory.push(prevFolder); //mane idk
			trace('dirHistory is now: ' + dirHistory);
			curSelected = 0;
			offset = 0;
	}

	createText();
	changeSelection(0);
}

function changeSelection(change:Int) {
	curSelected = FlxMath.wrap(curSelected + change, 0, currentDirs.length - 1);

	if (change == -1) {
		if (currentDirs.length > 18 && curSelected < 8 - offset && offset < 0) {
			offset++;
			textGroup.forEach(function(t:FlxText) {
				t.y += 10;
			});
		}
	} else if (change == 1) {
		if (currentDirs.length > 18 && curSelected > 9 - offset && 19 - offset < currentDirs.length) {
			offset--;
			textGroup.forEach(function(t:FlxText) {
				t.y -= 10;
			});
		}
	}

	//this code block does Nothing
	//its supposed to make the offset go back to 0 when wrapping the selection 
	//fix later
	if (curSelected < 0) {
		if (currentDirs.length > 18) {
			offset = 18 - currentDirs.length;
			textGroup.forEach(function(t:FlxText) {
				t.y += 10 * offset;
			});
		}
	} else if (curSelected > currentDirs.length) {
		trace('uh');
		textGroup.forEach(function(t:FlxText) {
			t.y -= 10 * offset;
		});
		offset = 0;
	}

	textGroup.forEach(function(text) {
		text.color = 0xFF000000;

		if (text.ID == curSelected)
			text.color = 0xFFFF0000;

	});
}

function select() {
	switch(currentDirs[curSelected][0]) {
		case 'Mario Party DS (E).nds':
			// TEMPORARY: go to main menu lolz
			exit();
			
	}
	if(currentDirs[curSelected][1] == null) {
		updateDirectories(false);
		changeSelection(0);
	}
}

function exit() {
	FlxG.scaleMode.width = FlxG.scaleMode.height = null;
	FlxG.stage.window.width = prevWindowProps.width;
	FlxG.stage.window.height = prevWindowProps.height;
	FlxG.stage.window.x = prevWindowProps.x;
	FlxG.stage.window.y = prevWindowProps.y;
	FlxG.switchState(new MainMenuState());
}

function update(elapsed:Float) {
	if (controls.UP_P || controls.DOWN_P)
		changeSelection(controls.DOWN_P ? 1 : -1);

	
	if (controls.ACCEPT) select();
	
	
	if (controls.BACK) {
		if (curFolder == '/') exit();
		else updateDirectories(true);
	}

	selection.y = (curSelected + offset) * 10 + 12;
}

public function createText() {
	textGroup.forEach(function(t:FlxText) {
		t.destroy();
	});

	textGroup.clear();

	for (i=>dir  in currentDirs) {
		var dirs:FlxText = new FlxText(-2, 10 * i + 6, 0, dir[0]);
		dirs.setFormat(Paths.font("pixelate-7.ttf"), 16, 0xFF000000, 'left');
		dirs.cameras = [mainCam];
		dirs.antialiasing = false;
		dirs.ID = i;
		textGroup.add(dirs);

		var sizes:FlxText = new FlxText(0, 10 * i + 6, 257, dir[1]);
		sizes.setFormat(Paths.font("pixelate-7.ttf"), 16, 0xFF000000, 'right');
		sizes.cameras = [mainCam];
		sizes.antialiasing = false;
		sizes.ID = i;
		textGroup.add(sizes);
	}
}