// health drain

public var hpDrainExclude = []; //add song names here to disable the hp drain in them
public var healthDrain:Float = 0.023;

function onDadHit() {
    for (s in hpDrainExclude) if (curSong == s) return;
    if (health > 0.3) health -= healthDrain;
}

// funny note cam movement
// these vars are `public` so they can be changed from any script

public var camNoteOffset:Int = 15;
public var enableCamNoteOffset:Bool = true;

function onNoteHit(e) {
    if (e.note.strumLine == strumLines.members[curCameraTarget] && enableCamNoteOffset) {
        camGame.targetOffset.set(
            (e.direction == 0 || e.direction == 3) ? (e.direction == 0 ? -camNoteOffset : camNoteOffset) : 0,
            (e.direction == 1 || e.direction == 2) ? (e.direction == 1 ? camNoteOffset : -camNoteOffset) : 0
        );
    }
}

function update() {
    var char = strumLines.members[curCameraTarget].characters[0];
    if (char != null && char.lastHit + (Conductor.stepCrochet * char.holdTime) < Conductor.songPosition && enableCamNoteOffset)
        camGame.targetOffset.set();
}

// jammi character stuff
// set noteskin on whatever strumline she is on
// and disable ghosttapping if main opponent
var jam = ['jammi', 'jammi-alt', 'jampush'];

using StringTools; //fuck you

function postCreate() {
    if(charCheck(cpu, jam)) ghostTapping = false; //vendie why.
}

function onStrumCreation(e) {
    if(charCheck(e.strum.strumLine, jam)) 
        e.sprite = 'game/notes/jamnote';
}

function onNoteCreation(e) {
    if(charCheck(e.note.strumLine, jam))
        e.noteSprite = 'game/notes/jamnote';
}

function charCheck(str, arr) {
    var charName = str.characters[0].curCharacter;
    for (n in arr) if(n.startsWith(charName)) return true;
    return false;
}