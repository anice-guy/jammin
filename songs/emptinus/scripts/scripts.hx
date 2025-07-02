var hudStuffs = [scoreTxt, accuracyTxt, missesTxt, iconP2];

function postCreate() {
	for (item in hudStuffs) {
		item.visible = false;
	}
}