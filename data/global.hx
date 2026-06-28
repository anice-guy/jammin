import funkin.backend.utils.WindowUtils;
import funkin.backend.assets.ModsFolder;
import openfl.text.TextFormat;
import openfl.text.TextField;
import sys.net.Host;
import Date;
import Sys;

var devText:TextField = new TextField();
var textFormat:TextFormat = new TextFormat();
var buildHostnames:Array<String> = [
    "awesome_computer/angg0x9",
    "DESKTOP-AF4GG0T/johndoe",
    "ubuntu/ubuntu",
    "localhost/u0_a338" // bro built the game on his phone
];
var hostname:String = buildHostnames[FlxG.random.int(0, buildHostnames.length - 1)];

function preStateSwitch() {
    WindowUtils.setWindow(); // set both window name and icon from modpack.ini
    Main.framerateSprite.codenameBuildField.text = "Powered by Codename Engine ^o^";
}

function getUser():String {
    var env = Sys.environment();

    // windows variable
    if (env.exists('USERNAME'))
        return env.get('USERNAME');

    // linux/mac variable
    if (env.exists('USER'))
        return env.get('USER');

    return null; //didnt find shit bro what os are you using
}

function updateText():Void {
	if (Sys.getEnv('SPECIAL_REDACT_VAR') == null) // i don't want to leak my real name when im recording LOL
	{
		devText.text = [
			"JOAFN development build",
			"build: " + hostname,
			"user: " + Host.localhost() + '/' + getUser() + ' (' + Sys.systemName() + ')',
			Date.now().toString()
		].join('\n');
	}

    devText.x = FlxG.random.int(0, FlxG.scaleMode.gameSize.x - devText.width);
    devText.y = FlxG.random.int(0, FlxG.scaleMode.gameSize.y - devText.height);
}

function new():Void {
    trace('LOADED MOD, DOING FUNNY,,,,');
    textFormat.font = ModsFolder.modsPath + ModsFolder.currentModFolder + "/fonts/Arial.ttf";
    textFormat.color = 0xFFFFFF;
    textFormat.size = 20;

    devText.defaultTextFormat = textFormat;
    devText.autoSize = 1; // TextFieldAutoSize.LEFT;
    devText.background = true;
    devText.backgroundColor = 0x000000;
    devText.selectable = false;
    devText.alpha = 0.5;
    updateText();

    FlxG.game.addChild(devText);
}

var timer:Float = 0.0;
function update(elapsed:Float):Void {
    timer += elapsed;
    if (timer >= 1) {
        timer = 0;
        updateText();
    }
}

function destroy():Void {
    trace('MOD IS GONE, UNDOING FUNNY,,,,,,');
    FlxG.game.removeChild(devText);
}
