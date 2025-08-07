import funkin.backend.utils.NdllUtil;
import funkin.backend.utils.WindowUtils;
import Sys;

var setWinIcon = NdllUtil.getFunction("ChangeWindowIcon", "mreow_set_window_icon", 1);

function preStateSwitch() {
    WindowUtils.setWindow(); // set both window name and icon from modpack.ini
    Main.framerateSprite.codenameBuildField.text = "Powered by Codename Engine ^o^";
}

function destroy() setWinIcon(Sys.getCwd() + 'icon.ico');