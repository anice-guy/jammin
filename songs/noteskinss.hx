function onStrumCreation(e) {
    var charName:String = e.strum.strumLine.characters[0].curCharacter;
    if (charName == 'jammi opt' || charName == 'jampush') e.sprite = 'game/notes/jamnote';
}

function onNoteCreation(e) {
    var charName:String = e.note.strumLine.characters[0].curCharacter;
    if (charName == 'jammi opt' || charName == 'jampush') e.noteSprite = 'game/notes/jamnote';
}