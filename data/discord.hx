import funkin.backend.utils.DiscordUtil;

function onGameOver() {
	DiscordUtil.changePresence('Game Over');
}

function onDiscordPresenceUpdate(e) {
	var data = e.presence;

	if(data.button1Label == null)
		data.button1Label = "Codename Engine Discord";
	if(data.button1Url == null)
		data.button1Url = "https://discord.gg/2NTCdsQvx4";
}

function onPlayStateUpdate() {
	DiscordUtil.changeSongPresence(
		"Playing a song",
		(PlayState.instance.paused ? "Paused" : ""),
		null,
		PlayState.instance.getIconRPC()
	);
}

function onMenuLoaded(name:String) {
	// Name is either "Main Menu", "Freeplay", "Title Screen", "Options Menu", "Credits Menu", "Beta Warning", "Update Available Screen", "Update Screen"
	DiscordUtil.changePresenceSince("In the Menus", null);
}

function onEditorTreeLoaded(name:String) {
	switch(name) {
		case "Character Editor":
			DiscordUtil.changePresenceSince("Choosing a Character", null);
		case "Chart Editor":
			DiscordUtil.changePresenceSince("Choosing a Chart", null);
		case "Stage Editor":
			DiscordUtil.changePresenceSince("Choosing a Stage", null);
	}
}

function onEditorLoaded(name:String, editingThing:String) {
	switch(name) {
		case "Character Editor":
			DiscordUtil.changePresenceSince("Editing a Character", null);
		case "Chart Editor":
			DiscordUtil.changePresenceSince("Editing a Chart", null);
		case "Stage Editor":
			DiscordUtil.changePresenceSince("Editing a Stage", null);
	}
}