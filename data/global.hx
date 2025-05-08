import funkin.backend.utils.NdllUtil;
import funkin.backend.utils.WindowUtils;
import funkin.backend.system.macros.GitCommitMacro;
import lime.graphics.Image;
import Sys;

var setWinIcon = NdllUtil.getFunction("ChangeWindowIcon", "mreow_set_window_icon", 1);

function preStateSwitch() {
    window.setIcon(Image.fromBytes(Assets.getBytes(Paths.image('engine/mod-icon'))));
    WindowUtils.winTitle = window.title = "Jammin' On A Friday Night";
    Main.framerateSprite.codenameBuildField.text = "^o^";
}

function destroy() {
    WindowUtils.winTitle = window.title = "Friday Night Funkin' - Codename Engine";
    Main.framerateSprite.codenameBuildField.text = 'Codename Engine ' + Main.releaseCycle + '\nCommit ' + engine.commit + ' (' + engine.hash + ')';
    setWinIcon(Sys.getCwd() + 'icon.ico');
}