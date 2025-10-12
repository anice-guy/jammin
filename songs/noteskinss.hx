var charToApply = ['jammi', 'jammi-alt', 'jampush'];

function onStrumCreation(e) {
    var charName = e.strum.strumLine.characters[0].curCharacter;
    for (fuck in charToApply)
        if (charName == fuck) 
            e.sprite = 'game/notes/jamnote';
}

function onNoteCreation(e) {
    var charName = e.note.strumLine.characters[0].curCharacter;
    for (fuck in charToApply)
        if (charName == fuck) 
            e.noteSprite = 'game/notes/jamnote';
}