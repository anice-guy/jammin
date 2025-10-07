var bgBoppers:Map<String, Dynamic> = [];

// IM A HOMOSEXUAL AND I HATE MYSELF so im hardcoding this FUCK YOUUUU
var charsToAdd = [
	{
		name: 'vend',
		asset: 'eepy vendie',
		pos: {x: 1585, y: 1010},
		scale: 1.2,
		beats: 4,
		anims: [
			{
				name: 'idle',
				prefix: 'eepy vendie idle',
				fps: 24,
				forced: false,
				offset: {x: 330, y: 530}
			},
			{
				name: 'huh',
				prefix: 'eepy vendie huh',
				fps: 16,
				forced: false,
				offset: {x: 272, y: 485}
			}
		]
	}
];

function create() {
	// if(curSong == 'jammin'){
	for (char in charsToAdd) {
		var spr = new FunkinSprite(char.pos.x, char.pos.y, Paths.image('stages/jammi room/bgBoppers/' + char.asset));
		spr.scale.set(char.scale, char.scale);
		spr.updateHitbox();
		for (anim in char.anims)
			spr.addAnim(anim.name, anim.prefix, anim.fps, false, anim.forced, null, anim.offset.x, anim.offset.y);
		spr.beatInterval = char.beats; // dance every 4 beats
		bgBoppers.set(char.name, spr);
		insert(members.indexOf(back) + 1, spr);
	}
	// }
}

function onEvent(e) {
	if (e.event.name != 'bg chars anims')
		return;
	switch (e.event.params[0]) {
		case 'vendie wake':
			bgBoppers['vend'].playAnim('huh', true);
	}
}

// dance anim logic partially taken from Character and FunkinSprite classes
function beatHit(curBeat)
	for (char in bgBoppers)
		if ((curBeat + char.beatOffset) % char.beatInterval == 0)
			switch (char.lastAnimContext) {
				case 'DANCE':
					char.playAnim('idle', null, 'DANCE');
				case 'LOCK':
					if (char.getAnimName() == null)
						char.playAnim('idle', null, 'DANCE');
				default:
					if (char.getAnimName() == null || char.isAnimFinished())
						char.playAnim('idle', null, 'DANCE');
			}
