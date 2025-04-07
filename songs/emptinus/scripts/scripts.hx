import funkin.backend.utils.ShaderResizeFix;
import Sys;
import flixel.FlxSprite;
import Std;

var totalTime:Float;
var songLength;

function postCreate()
{
	scoreTxt.visible = iconP2.visible = accuracyTxt.visible = missesTxt.visible = false;
}