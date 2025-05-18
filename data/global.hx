import funkin.backend.utils.NdllUtil;
import funkin.backend.utils.WindowUtils;
import funkin.backend.system.macros.GitCommitMacro;
import lime.graphics.Image;
import Sys;

var setWinIcon = NdllUtil.getFunction("ChangeWindowIcon", "mreow_set_window_icon", 1);
var redirectStates:Map<FlxState, String> = [
    MainMenuState => "JamminMenuState"
];

function preStateSwitch() {
    window.setIcon(Image.fromBytes(Assets.getBytes(Paths.image('mod-icon'))));
    WindowUtils.winTitle = window.title = "Jammin' On A Friday Night";
    Main.framerateSprite.codenameBuildField.text = "Powered by Codename Engine ^o^";

    for (redirectState in redirectStates.keys())
        if (Std.isOfType(FlxG.game._requestedState, redirectState))
            FlxG.game._requestedState = new ModState(redirectStates.get(redirectState));
}

function destroy() {
    WindowUtils.winTitle = window.title = "Friday Night Funkin' - Codename Engine";
    Main.framerateSprite.codenameBuildField.text = 'Codename Engine ' + Main.releaseCycle + '\nCommit ' + engine.commit + ' (' + engine.hash + ')';
    setWinIcon(Sys.getCwd() + 'icon.ico');
}