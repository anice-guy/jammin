var charToApply = ['jammi', 'jammi-alt', 'jampush'];

function onStrumCreation(e) {
    var charName:String = e.note.strumLine.characters[0].curCharacter; // this shit might not be necessary but i dont care at this point
    for (fuck in charToApply)
        if (fuck == dad.curCharacter) 
            e.sprite = 'game/notes/jamnote';
}

function onNoteCreation(e) {
    var charName:String = e.note.strumLine.characters[0].curCharacter;
    for (fuck in charToApply)
        if (fuck == dad.curCharacter) 
            e.sprite = 'game/notes/jamnote';
}