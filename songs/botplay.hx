//script taken from the cne discord server -angg
// !!!!!!!!!! REMOVE THIS FILE ON RELEASE !!!!!!!!!!
var botplay:Bool = false;
var botplayHits:Int = 0;

function postUpdate(elapsed)
{
    if(FlxG.keys.justPressed.B)
    {
        botplay = !botplay;
        playerStrums.cpu = !playerStrums.cpu;
        //camHUD.visible = !camHUD.visible;
    }
    if (botplay)
        scoreTxt.text = "BOT Score: " + songScore;
}

function onNoteHit(event)
{
    for (char in playerStrums.characters)
    {
        if (botplay && event.character == char) 
        {
            if (!event.note.isSustainNote)
            {
                event.countAsCombo = true;
                event.ratingScale = 0;
                event.countScore = true; event.score = 300;
                accuracyPressedNotes--;
                displayCombo(event);
                botplayHits++;
            }
            playerStrums.addHealth(0.023);
        }
    }
}

function onSongEnd()
    if (botplayHits > 0) combo = 0;