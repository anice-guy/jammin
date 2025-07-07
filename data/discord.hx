import funkin.backend.utils.DiscordUtil;

function onGameOver()
	DiscordUtil.changePresence('game over wompwomp');

function onPlayStateUpdate()
	DiscordUtil.changeSongPresence("peak mod amirite", null, null, PlayState.instance.getIconRPC());

function onMenuLoaded(name:String)
	// Name is either "Main Menu", "Freeplay", "Title Screen", "Options Menu", "Credits Menu", "Beta Warning", "Update Available Screen", "Update Screen"
	DiscordUtil.changePresenceSince("INDEV", null);

function onEditorTreeLoaded(name:String) {
	DiscordUtil.changePresenceSince("Choosing something...", null);
	/*switch(name) {
		case "Character Editor":
			DiscordUtil.changePresenceSince("Choosing a Character", null);
		case "Chart Editor":
			DiscordUtil.changePresenceSince("Choosing a Chart", null);
		case "Stage Editor":
			DiscordUtil.changePresenceSince("Choosing a Stage", null);
	}*/
}

function onEditorLoaded(name:String, editingThing:String) {
	DiscordUtil.changePresenceSince("Editing something...", null);
	/*switch(name) {
		case "Character Editor":
			DiscordUtil.changePresenceSince("Editing a Character", null);
		case "Chart Editor":
			DiscordUtil.changePresenceSince("Editing a Chart", null);
		case "Stage Editor":
			DiscordUtil.changePresenceSince("Editing a Stage", null);
	}*/
}