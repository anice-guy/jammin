import funkin.backend.utils.WindowUtils;
import funkin.backend.system.macros.GitCommitMacro;
import lime.graphics.Image;

function preStateSwitch() {
    window.setIcon(Image.fromBytes(Assets.getBytes(Paths.image('mod-icon'))));
    WindowUtils.winTitle = window.title = "Jammin' On A Friday Night";
    Main.framerateSprite.codenameBuildField.text = "^o^";
}

function destroy() WindowUtils.winTitle = window.title = "Friday Night Funkin' - Codename Engine";