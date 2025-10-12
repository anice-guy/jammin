// Original Script by Ormalawayo Edited By Malloy
// y editado again por angg pq tengo ganas shh shut up
// e hice que la animacion de los strums no sean forzadas al 'idle' (linead 27)

static var curBotplay:Bool = false;
public var __blockedInputs:Bool = false;

function postCreate() {
	for (strumLine in strumLines) {
		strumLine.onNoteUpdate.add(botplayUpdate);
	}
}

function botplayUpdate(e) {
	if (curBotplay && !e.note.strumLine.cpu && !e.note.avoid && !e.note.wasGoodHit && e.note.strumTime < Conductor.songPosition) {
		goodNoteHit(e.note.strumLine, e.note);
		validScore = false;
	}
	if (curBotplay) scoreTxt.text = "BOT Score: " + songScore;
	__blockedInputs = curBotplay;
}

function onInputUpdate(e) if (curBotplay) e.cancel();

function update() {
	if (FlxG.keys.justPressed.B) curBotplay = !curBotplay; // toggle with B

	if (curBotplay) {
		for (strumLine in strumLines) {
			for (strum in strumLine){
				if (!strumLine.cpu && strum.lastHit + (Conductor.crochet / 2) < Conductor.songPosition && strum.getAnim() == "confirm")
					strum.playAnim("static");
			}
		}
	}
}


function onNoteHit(e) if (e.note.strumLine == player && !e.note.isSustainNote) e.showSplash = true;