// script originally made by Kaite#1102 for psych engine
// ported to cne by @a.nice_guy
import StringTools;

//config
var config = {
    checkForBf: false, // def: false
    beatsBefore: 2, // def: 2
    keybind: 'back', // doesnt do anything rn
};
// no more config, stuff below dont touchhhhhhh

var skipTime:Float = 0;
var canSkip:Bool = true;

function postCreate() {
    // codename engine is weird...
    var strum = cpu; if (config.checkForBf) strum = player;
    skipTime = strum.notes.members[strum.notes.length - 1].strumTime - Conductor.crochet * config.beatsBefore;
}

function update() {
    if (canSkip && Conductor.songPosition < skipTime) {
        if (config.keybind != '' && PlayState.instance.controls.BACK) {
            canSkip = false;
            FlxG.sound.play(Paths.sound('menu/confirm'), 1);
            camHUD.flash(0x55FFFFFF, Conductor.crochet*0.001, true);
            setSongTime(skipTime);
        }
    }
}

function songStart() canSkip = false;


// function taken from psych
function setSongTime(time:Float) {
    FlxG.sound.music.pause();
    vocals.pause();

    FlxG.sound.music.time = time - Conductor.songOffset;
    FlxG.sound.music.play();

    if (Conductor.songPosition < vocals.length) {
        vocals.time = time - Conductor.songOffset;
        vocals.play();
    } else vocals.pause();

    Conductor.songPosition = time;
}