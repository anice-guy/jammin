import funkin.backend.utils.WindowUtils;

function preStateSwitch() {
    WindowUtils.setWindow(); // set both window name and icon from modpack.ini
    Main.framerateSprite.codenameBuildField.text = "Powered by Codename Engine ^o^";
}