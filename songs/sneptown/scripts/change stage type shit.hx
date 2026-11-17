import funkin.game.Stage;

var piss = 'stages/backrooms';

function create() {
    
}

//slop
function beatHit(b) {
    if (b == 100) {
        for (spr in stage.stageSprites) {
            spr.destroy();
        }

        remove(stage);
        stage.destroy();
        add(stage = new Stage('backrooms'));
        for (strum in strumLines) {
            var charPosName:String = strum.position == null ? (switch(strum.type) {
				case 0: "dad";
				case 1: "boyfriend";
				case 2: "girlfriend";
			}) : strum.position;

            for (k=>char in strum.characters) {
                remove(char, true);
                stage.applyCharStuff(char, charPosName,k);
            }
        }
    }
}