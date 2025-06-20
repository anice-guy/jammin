var isCamForced:Bool = false;

function onEvent(e) {
    var vars = e.event.params;
    if (e.event.name == 'Set Camera Position') {
        var xPos:Null = Std.parseFloat(vars[0]);
		var yPos:Null = Std.parseFloat(vars[1]);
		if(Math.isNaN(xPos)) xPos = null;
		if(Math.isNaN(yPos)) yPos = null;

        isCamForced = false;
        if(xPos != null || yPos != null) {
            isCamForced = true;
            if(xPos == null) xPos = 0;
            if(yPos == null) yPos = 0;
            camFollow.x = xPos;
            camFollow.y = yPos;
        }
    }
}

function onCameraMove(e)
    if (isCamForced) e.cancel();