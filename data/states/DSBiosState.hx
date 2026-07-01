import nds.ButtonGroup;
import nds.Button;
import nds.PaletteSprite;
import nds.PaletteText;
import flixel.group.FlxGroup;
import hxvlc.flixel.FlxVideoSprite;
import funkin.backend.system.framerate.Framerate;
import openfl.system.Capabilities;
import openfl.geom.Rectangle;
import openfl.display.BitmapData;

import Date;
import DateTools;
import Sys;
import sys.thread.Mutex;

enum DSState {
	Welcome;
	BIOS;
	BIOSSettings;
	FlashCart;
}

public var topCanvas:FlxSprite;
public var bottomCanvas:FlxSprite;
public var topScreen:FlxCamera;
public var bottomScreen:FlxCamera;
public var mainCam:FlxCamera;
public var topBar:PaletteSprite;
public var clock:FlxSprite;
public var clockHands:FlxSprite;
public var blackLine:FlxSprite;
public var battery:FlxSprite;
public var lastBatteryCheck:Float = 0;
public var cartMode:FlxSprite;
public var gbaIndicator:FlxSprite;
public var currFav:Int = 10;
public var nameText:PaletteText;
public var timeText:PaletteText;
public var dateText:PaletteText;
public var calendar:FlxSprite;
public var calendarTextGroup:FlxGroup;
public var oldDay:Int = -1;
public var palette:BitmapData;
public var dayIndicator:PaletteSprite;
public var separators:FlxSprite;
public var intro:DSVideo;
public final mutex = new Mutex();
public var finishedVideo:Bool = false;
public var introStatic:FlxSprite;
public var broWait:FlxSprite;
public var touch:FlxText;
public var dsState:DSState;
public var touchTimer:FlxTimer;
public var lazyAss:FlxTimer;
public var doItYourself:Bool = false;
public var activeGroup:ButtonGroup;
public var mainMenuGroup:ButtonGroup;
public var game:Button;
public var pictochat:Button;
public var exit:Button;
public var gamePak:FlxSprite;
public var brightness:Button;
public var settings:Button;
public var alarm:Button;
public var overlay:FlxSprite;
public var message:FlxSprite;
public var shutdown:FlxText;

public static var prevWindowProps = {x: 0, y:0, width: 1280, height: 720};

function create() {
    Main.forceGPUOnlyBitmapsOff = true; // I LOVE LIME !!!!!!!!
    FlxG.sound.music.stop();
    FlxG.sound.soundTrayEnabled = false;

    dsState = DSState.Welcome;

    palette = FlxG.bitmap.add(Paths.image('menus/bios/palette')).bitmap;

    prevWindowProps.width = FlxG.stage.window.width;
    prevWindowProps.height = FlxG.stage.window.height;
    prevWindowProps.x = FlxG.stage.window.x;
    prevWindowProps.y = FlxG.stage.window.y;

    FlxG.scaleMode.width = 256;
    FlxG.scaleMode.height = 384;

    // integer scaling wow
    var scaledWidth = Capabilities.screenResolutionX / FlxG.scaleMode.width;
    var scaledHeight = (Capabilities.screenResolutionY - 50) / FlxG.scaleMode.height; // -50 to account for the taskbar in tiny resolutions (like my fuckass laptop)
    var factor = Math.floor(Math.min(scaledWidth, scaledHeight));
    if (factor < 1) factor = 1;

    //FlxG.resizeWindow(FlxG.scaleMode.width * factor, FlxG.scaleMode.height * factor);
    // `resizeWindow` doesnt update the game position for some reason, so i gotta do it the ugly way
    FlxG.stage.window.width = FlxG.scaleMode.width * factor;
    FlxG.stage.window.height = FlxG.scaleMode.height * factor;

    FlxG.stage.window.move(
        prevWindowProps.x + ((prevWindowProps.width / 2) - (FlxG.stage.window.width / 2)),
        prevWindowProps.y + ((prevWindowProps.height / 2) - (FlxG.stage.window.height / 2))
    );

    Framerate.debugMode = 0;

    
    topScreen = new FlxCamera(0, 0, 256, 192);
    topScreen.pixelPerfectRender = true;
    topScreen.bgColor = FlxColor.WHITE;
    FlxG.cameras.add(topScreen, false);
    
    bottomScreen = new FlxCamera(0, 192, 256, 192);
    bottomScreen.pixelPerfectRender = true;
    bottomScreen.bgColor = FlxColor.WHITE;
    FlxG.cameras.add(bottomScreen, false);
    
    mainCam = new FlxCamera();
    mainCam.pixelPerfectRender = true;
    mainCam.bgColor = 0;
    FlxG.cameras.add(mainCam, false);

    topCanvas = new FlxSprite(0, 0, Paths.image('menus/bios/topBg'));
    topCanvas.antialiasing = false;
    topCanvas.cameras = [topScreen];
    add(topCanvas);

    bottomCanvas = new FlxSprite(0, 0, Paths.image('menus/bios/bottomBg'));
    bottomCanvas.antialiasing = false;
    bottomCanvas.cameras = [bottomScreen];
    add(bottomCanvas);

    clock = new FlxSprite(14, 46).loadGraphic(Paths.image('menus/bios/dsclock'));
    clock.antialiasing = false;
    clock.cameras = [topScreen];
    add(clock);

    clockHands = new FlxSprite(14, 46).makeGraphic(99, 99, 0x00000000, true);
    clockHands.antialiasing = false;
    clockHands.cameras = [topScreen];
    add(clockHands);

    topBar = new PaletteSprite(0, -16);
    topBar.loadGraphic(Paths.image('menus/bios/topBar'), false, 0, 0);
    topBar.antialiasing = false;
    topBar.cameras = [topScreen];
    add(topBar);

    blackLine = new FlxSprite(0, -1).makeGraphic(256, 1, 0xFF000000);
    blackLine.cameras = [topScreen];
    add(blackLine);

    gbaIndicator = new FlxSprite(210, -14).loadGraphic(Paths.image('menus/bios/gbaIndicator'));
    gbaIndicator.antialiasing = false;
    gbaIndicator.cameras = [topScreen];
    add(gbaIndicator);

    cartMode = new FlxSprite(226, -14).loadGraphic(Paths.image('menus/bios/cartMode'));
    cartMode.antialiasing = false;
    cartMode.cameras = [topScreen];
    add(cartMode);

    battery = new FlxSprite(242, -12).loadGraphic(Paths.image('menus/bios/battery'));
    battery.antialiasing = false;
    battery.cameras = [topScreen];
    add(battery);

    var name = "REDACTED";
	if (Sys.getEnv('SPECIAL_REDACT_VAR') == null) // same here
		name = #if windows Sys.getEnv('USERNAME') #else Sys.getEnv('USER') #end; // i found out i can use compile flags in this
    nameText = new PaletteText(0, -17, 0, name, 16);
    nameText.setFormat(Paths.font("BIOSSmall.ttf"), 16, 0xFFFFFFFF, 'left');
    nameText.antialiasing = false;
    nameText.cameras = [topScreen];
    add(nameText);

    timeText = new PaletteText(144, -17, 32, "00:00", 16);
    timeText.setFormat(Paths.font("BIOSSmall.ttf"), 16, 0xFFFFFFFF, 'center');
    timeText.antialiasing = false;
    timeText.cameras = [topScreen];
    add(timeText);

    dateText = new PaletteText(176, -17, 32, "00/00", 16);
    dateText.setFormat(Paths.font("BIOSSmall.ttf"), 16, 0xFFFFFFFF, 'center');
    dateText.antialiasing = false;
    dateText.cameras = [topScreen];
    add(dateText);

    separators = new FlxSprite(143, -16).loadGraphic(Paths.image('menus/bios/separators'));
    separators.antialiasing = false;
    separators.cameras = [topScreen];
    add(separators);

    calendar = new FlxSprite(126, 31).loadGraphic(Paths.image('menus/bios/calendar'));
    calendar.antialiasing = false;
    calendar.cameras = [topScreen];
    add(calendar);

    dayIndicator = new PaletteSprite(0, 0);
    dayIndicator.loadGraphic(Paths.image('menus/bios/dayIndicator'));
    dayIndicator.antialiasing = false;
    dayIndicator.cameras = [topScreen];
    add(dayIndicator);

    calendarTextGroup = new FlxTypedGroup();
    setUpDays(calendarTextGroup, 127, 32);
    calendarTextGroup.cameras = [topScreen];
    add(calendarTextGroup);

    gamePak = new FlxSprite(33, 121).loadGraphic(Paths.image('menus/bios/gamePak'));
    gamePak.antialiasing = false;
    gamePak.cameras = [bottomScreen];
    add(gamePak);

    game = new Button(33, 25, Paths.image('menus/bios/game'), Paths.image('menus/bios/gamePressed'), Paths.image('menus/bios/gameAway'));
    game.antialiasing = false;
    game.onClick = function(b:Button) {
        skipTransIn = true; //this doesnt work lmao
        var curGroup = activeGroup.cursorGroup;
        FlxTween.tween(game, {y: -game.height}, 0.2, {onComplete: function(_) {
                for (obj in [game, pictochat, exit, gamePak, brightness, settings, alarm, curGroup.topleft, curGroup.topright, curGroup.bottomright, curGroup.bottomleft])
                    FlxTween.tween(obj, {alpha: 0}, 0.2);

                new FlxTimer().start(0.2, (_)->{
                    mainCam.fade(FlxColor.WHITE, 0.5, false, ()->{
                            new FlxTimer().start(0.2, (_)->{ FlxG.switchState(new ModState('YSMenuState')); });
                    });
                });
        }});
    }

    pictochat = new Button(33, 73, Paths.image('menus/bios/pictochat'), Paths.image('menus/bios/pictochatPressed'), Paths.image('menus/bios/pictochatAway'));
    pictochat.antialiasing = false;
    pictochat.onClick = function(b:Button) {
        trace("button pressed: pictochat");
    }

    exit = new Button(129, 73, Paths.image('menus/bios/exitBios'), Paths.image('menus/bios/exitBiosPressed'), Paths.image('menus/bios/exitBiosAway'), Paths.sound('bios/select'));
    exit.antialiasing = false;
    exit.onClick = function(b:Button) {
        activeGroup.movable = false;
        for (button in [game, pictochat, exit, brightness, settings, alarm]) button.pressable = false;
        FlxTween.tween(message, {y: message.y - 192 + 63}, 0.2);
        FlxTween.tween(shutdown, {y: shutdown.y - 192 + 63}, 0.2);
        new FlxTimer().start(2, (_)->{

            mainCam.fade(FlxColor.BLACK, 0.5, false, ()->{
                FlxG.scaleMode.width = null;
                FlxG.scaleMode.height = null;
                FlxG.stage.window.width = prevWindowProps.width;
                FlxG.stage.window.height = prevWindowProps.height;
                FlxG.stage.window.x = prevWindowProps.x;
                FlxG.stage.window.y = prevWindowProps.y;
                FlxG.switchState(new MainMenuState());
            });
        });
    }

    brightness = new Button(10, 175, Paths.image('menus/bios/brightness'), null, null, Paths.sound('bios/brightness'), true, false);
    brightness.antialiasing = false;
    brightness.cursorOffsets = [-7, -6, 9, -6, 9, 5, -7, 5];
    brightness.extraData = 0; //use as index
    brightness.onClick = function(b:Button) {
        var values = [0, 0.4, 0.7, 0.9];
        overlay.alpha = values[b.extraData = FlxMath.wrap(b.extraData + 1, 0, 3)];
    }

    settings = new Button(117, 170, Paths.image('menus/bios/settings'), Paths.image('menus/bios/settingsPressed'), Paths.image('menus/bios/settingsAway'));
    settings.antialiasing = false;
    settings.cursorOffsets = [-2, -1, 3, -1, 3, 0, -2, 0];
    settings.onClick = function(b:Button) {
        trace("button pressed: settings");
    }

    alarm = new Button(235, 175, Paths.image('menus/bios/alarm'), null, null, '', true, false);
    alarm.antialiasing = false;
    alarm.cursorOffsets = [-7, -6, 9, -6, 9, 5, -7, 5];
    alarm.onClick = function(b:Button) {
        trace("button pressed: alarm");
    }

    var cursor = new PaletteSprite(0, 0);
    cursor.loadGraphic(Paths.image('menus/bios/dsCursor'));
    cursor.antialiasing = false;

    mainMenuGroup = new ButtonGroup(0, {x: 0, y: 0}, cursor, "FF8100FFFFFF0FF900F09601FFFFFF18F702FF6F0321AF046FFF05FF7F0339BF047FFF05",
        [game, pictochat, exit, brightness, settings, alarm], {x: 3, y: 4});
    mainMenuGroup.movable = false;
    mainMenuGroup.cameras = [bottomScreen];
    add(mainMenuGroup);

    activeGroup = mainMenuGroup;

    for (o in state) {
        if (o.hasPalette) {
            o.setPalette(palette, currFav);
        }
    }

    activeGroup.cursorGroup.topleft.setPalette(palette, currFav); // the rest of the group is just copies of the top left

    message = new FlxSprite(25, 192).loadGraphic(Paths.image("menus/bios/dsmessage"));
    message.antialiasing = false;
    message.cameras = [bottomScreen];
    add(message);

    shutdown = new FlxText(0, 0, 0, "The system will now shut down.");
    shutdown.setFormat(Paths.font("BIOSNormal.ttf"), 16);
    shutdown.antialiasing = false;
    shutdown.x = (message.width - shutdown.width) / 2 + 25;
    shutdown.y = (message.height - shutdown.height) / 2 + 192;
    shutdown.cameras = [bottomScreen];
    add(shutdown);

    overlay = new FlxSprite(0, 0).makeGraphic(256, 384, 0xFF000000);
    overlay.alpha = 0;
    overlay.cameras = [mainCam];
    add(overlay);

    broWait = new FlxSprite(0, 0).makeGraphic(256, 384, 0xFFFFFFFF);
    broWait.cameras = [mainCam];
    add(broWait);

    introStatic = new FlxSprite(0, 0).loadGraphic(Paths.image('menus/bios/dsintrostatic'));
    introStatic.antialiasing = false;
    introStatic.cameras = [mainCam];
    introStatic.alpha = 0;
    add(introStatic);

    touch = new FlxText(0, 357, 256, "Touch the Touch Screen to continue.", 16);
    touch.setFormat(Paths.font("BIOSNormal.ttf"), 16, 0xFF000000, 'center');
    touch.alpha = 0;
    touch.antialiasing = false;
    touch.cameras = [mainCam];
    add(touch);

    add(intro = new FlxVideoSprite());
    intro.cameras = [mainCam];
    intro.bitmap.onEndReached.add(function() {
        intro.destroy();
        finishedVideo = true;
    });
    intro.antialiasing = false;


    Main.execAsync(function() {
        if (intro.load(Paths.video('dsIntro'))) 
            new FlxTimer().start(0.001, function(_) {
                mutex.acquire();
                intro.play();
                mutex.release();
            });
        else {
            mutex.acquire();
            trace('couldnt load vid for sum reason lmao sorry');
            finishedVideo = true;
            mutex.release();
        }
	});

    lazyAss = new FlxTimer().start(60, function(timer:FlxTimer) {
        doItYourself = true;
    });
}

function fadeInAndOut(text:FlxText) {
    FlxTween.tween(text, {alpha: 1}, 0.5).then(FlxTween.tween(text, {alpha: 0}, 0.5));
}

var curSec;
var prevSec;

function update(dt) {
    FlxG.stage.quality = 2; //StageQuality.LOW

    switch(dsState) {
        case DSState.Welcome:
            if (touchTimer == null && finishedVideo) {
                introStatic.alpha = 1;
                touchTimer = new FlxTimer().start(1, function(_) {
                    FlxTween.tween(touch, {alpha: 1}, 0.5).then(FlxTween.tween(touch, {alpha: 0}, 0.5));
                }, 0);
            }
            if ((touchTimer != null) || doItYourself) {
                var position = FlxG.mouse.getPositionInCameraView(mainCam);
                lazyAss.cancel();
                if ((FlxG.mouse.justPressed && (position.y >= 192 && position.y <= 383 && position.x >= 0 && position.x <= 255)) || controls.ACCEPT) {
                    dsState = DSState.BIOS;
                    for(obj in [introStatic, touch]) {
                        FlxTween.cancelTweensOf(obj);
                        FlxTween.tween(obj, {alpha: 0}, 0.25);
                    }

                    touchTimer.cancel();

                    new FlxTimer().start(0.25, function(timer:FlxTimer) {
                        var curGroup = activeGroup.cursorGroup;
                        for (obj in [game, pictochat, exit, gamePak, brightness, settings, alarm, curGroup.topleft, curGroup.topright, curGroup.bottomright, curGroup.bottomleft])
                            obj.alpha = 0.001;

                        for (obj in [topCanvas, bottomCanvas, clock, clockHands, calendar, dayIndicator]) {
                            obj.alpha = 0.001;
                            FlxTween.tween(obj, {alpha: 1}, 0.25);
                        }

                        calendarTextGroup.forEachAlive(function(text) {
                            text.alpha = 0.001;
                            FlxTween.tween(text, {alpha: 1}, 0.25);
                        });

                        broWait.alpha = 0;
                    });

                    new FlxTimer().start(0.5, function(timer:FlxTimer) {
                        var curGroup = activeGroup.cursorGroup;
                        for (obj in [game, pictochat, exit, gamePak, brightness, settings, alarm, curGroup.topleft, curGroup.topright, curGroup.bottomright, curGroup.bottomleft]) {
                            obj.alpha = 0.001;
                            FlxTween.tween(obj, {alpha: 1}, 0.25);
                        }
                        
                        for (obj in [topBar, nameText, timeText, dateText, separators, blackLine, battery, cartMode, gbaIndicator])
                            FlxTween.tween(obj, {y: obj.y + 16}, 0.25);
                    });

                    new FlxTimer().start(0.75, function(timer:FlxTimer) {
                        for (button in [game, pictochat, exit, brightness, settings, alarm])
                            button.pressable = true;

                        activeGroup.movable = true;
                    });
                }
            }

        case DSState.BIOS:
            if (FlxG.keys.justPressed.C) {
                currFav = (++currFav) % 16;
                trace('changing palette index to', currFav);

                for (o in state) {
                    if (o.hasPalette) {
                        o.setPalette(palette, currFav);
                    }
                }

                activeGroup.cursorGroup.topleft.setPalette(palette, currFav);
            }
            
            if (controls.LEFT_P) {
                activeGroup.move(0);
            } else if (controls.UP_P) {
                activeGroup.move(1);
            } else if (controls.RIGHT_P) {
                activeGroup.move(2);
            } else if (controls.DOWN_P) {
                activeGroup.move(3);
            }
            
            if (controls.ACCEPT) activeGroup.select();

            var curDate = Date.now();
            var secs = curDate.getSeconds();
            var mins = curDate.getMinutes();
            var hours = curDate.getHours() + (mins / 60);
            var day = curDate.getDate();
            var month = curDate.getMonth() + 1;

            if (oldDay != -1 && oldDay != day) {
                setUpDays(calendarTextGroup, 126, 31);
            }

            oldDay = day;

            curSec = secs;
            if (curSec != prevSec)
                FlxG.sound.play(Paths.sound('bios/clock_tick'));
            prevSec = secs;


            var ms = Sys.time() % 1;
            var delim = " ";
            if (ms <= 0.5) {
                delim = ":";
            } else {
                delim = " ";
            }

            timeText.text = "";
            addLeading(timeText, Std.int(hours));
            timeText.text += Std.string(Std.int(hours));
            timeText.text += delim;
            addLeading(timeText, mins);
            timeText.text += Std.string(mins);

            dateText.text = "";
            addLeading(dateText, month);
            dateText.text += Std.string(month);
            dateText.text += "/";
            addLeading(dateText, day);
            dateText.text += Std.string(day);

            clockHands.pixels.fillRect(clockHands.pixels.rect, FlxColor.TRANSPARENT);

            clockHandFix(32, (2 * Math.PI / 60) * mins - Math.PI / 2, 0xFF787878);
            clockHandFix(24, (2 * Math.PI / 12) * hours - Math.PI / 2, 0xFF787878);
            clockHandFix(36, (2 * Math.PI / 60) * secs - Math.PI / 2, palette.getPixel32(7, currFav));

            clockHands.pixels.fillRect(new Rectangle(47, 47, 5, 5), 0xFF484848);

            // check battery status every 5 seconds
            if (FlxG.game.ticks - lastBatteryCheck > 5000)
            {
                lastBatteryCheck = FlxG.game.ticks;
                var batInfo = getBattery();
                var percent = batInfo[1];
                battery.visible = true;
                if (percent >= 0 && percent <= 25)
                {
                    battery.loadGraphic(Paths.image('menus/bios/batteryLow'), false, 0, 0);
                    battery.color = 0xFF0000; // red
                }
                else if (percent <= 75)
                {
                    battery.loadGraphic(Paths.image('menus/bios/battery'), false, 0, 0);
                    battery.color = 0xFFFF00; // yellow
                }
                else
                {
                    battery.loadGraphic(Paths.image('menus/bios/battery'), false, 0, 0);
                    battery.color = 0x00FF00; // green
                }
            }
    }
}

function destroy() {
    FlxG.sound.soundTrayEnabled = true; //lol
    Main.forceGPUOnlyBitmapsOff = false;
}

function cleanLine(startX, startY, endX, endY, color, image) {
    var slope = (endY - startY) / (endX - startX);
    if (slope == Math.POSITIVE_INFINITY) {
        for (i in 0...(endY - startY)) {
            image.setPixel32(startX, i + startY, color);
        }
    } else if (slope >= -1 && slope <= 1) {
        for (i in Std.int(Math.min(0, (endX - startX)))...Std.int(Math.max(0, (endX - startX)))) {
            image.setPixel32(i + startX, Math.round(slope * i) + startY, color);
        }
    } else {
        for (i in Std.int(Math.min(0, (endY - startY)))...Std.int(Math.max(0, (endY - startY)))) {
            image.setPixel32(Math.round(Math.pow(slope, -1) * i) + startX, i + startY, color);
        }
    }

    return slope;
}

function clockHandFix(length, angle, color) {
    var slope = cleanLine(49, 49, Math.round(49 + length * Math.cos(angle)), Math.round(49 + length * Math.sin(angle)), color, clockHands.pixels);
    var offset = {x: 0, y: 0};
    if (slope == Math.POSITIVE_INFINITY) {
        if (Math.sin(angle) < 1) {
            offset.x = -1;
        } else {
            offset.x = 1;
        }
    } else if (slope >= -1 && slope <= 1) {
        if (Math.cos(angle) < 1) {
            offset.y = -1;
        } else {
            offset.y = 1;
        }
    } else {
        if (Math.sin(angle) < 1) {
            offset.x = -1;
        } else {
            offset.x = 1;
        }
    }
    
    cleanLine(49 + Std.int(offset.x), 49 + Std.int(offset.y), Math.round(49 + offset.x + length * Math.cos(angle)),
        Math.round(49 + offset.y + length * Math.sin(angle)), color, clockHands.pixels);
}

function removeSpacers(text:FlxText, depth:Int = 13) {
    for (i in 0...Std.int(text.width)) {
        text.pixels.setPixel32(i, depth, 0x00000000);
    }
}

function addLeading(text:FlxText, num:Int) {
    if (num < 10) {
        text.text += "0";
    }
}

// elem 0: charging (0 if no, 1 if yes)
// elem 1: percentage (-1 if no battery, 0-100 if battery);
function getBattery() {
    var ret = [0, -1];
    #if windows
    try
    {
        /*
            quite awesome right?
            https://learn.microsoft.com/en-us/windows/win32/cimwin32prov/win32-battery
        */
        var charging = new sys.io.Process("wmic path Win32_Battery Get BatteryStatus", null);
        if (charging.stderr.readAll().toString().split("\n")[0] != "")
            return ret;
        var val:Int = Std.parseInt(charging.stdout.readAll().toString().split("\n")[1]);
        if (val == 1 || (val >= 3 && val <= 5) || val == 10)
            ret[0] = 0;
        else
            ret[0] = 1;
        var batteryPct = Std.parseInt(new sys.io.Process("WMIC PATH Win32_Battery Get EstimatedChargeRemaining", null).stdout.readAll().toString().split("\n")[1]);
        ret[1] = batteryPct;
    }
    catch (e:Dynamic) {}
    #elseif linux
    try
    {
        /*
            i love research
            https://unix.stackexchange.com/questions/726822/understanding-power-supply-files
            https://kernel.googlesource.com/pub/scm/linux/kernel/git/rzhang/linux/+/bb48a59135926ece9b1361e8b96b33fc658830bc/Documentation/ABI/testing/sysfs-class-power
            https://www.kernel.org/doc/html/v6.11/power/power_supply_class.html
        */
        var sysFs = sys.FileSystem.readDirectory("/sys/class/power_supply/");
        for (entry in sysFs)
        {
            if (entry.startsWith("BAT"))
            {
                if (sys.FileSystem.exists("/sys/class/power_supply/" + entry + "/capacity"))
                    ret[1] = Std.parseInt(sys.io.File.getContent("/sys/class/power_supply/" + entry + "/capacity"));
                if (sys.FileSystem.exists("/sys/class/power_supply/" + entry + "/status"))
                {
                    var status = sys.io.File.getContent("/sys/class/power_supply/" + entry + "/status").trim();
                    ret[0] = (status == "Charging" || status == "Full") ? 1 : 0;
                }
                break;
            }
        }
    }
    catch (e:Dynamic) {}
    #elseif mac
    try
    {
        /*
            thank you fih :pray:
            https://ss64.com/mac/pmset.html
            https://www.unix.com/man_page/osx/1/pmset/
        */
        var pmset = new sys.io.Process("pmset", ["-g", "batt"]);
        var output = pmset.stdout.readAll().toString();
        var percentMatch = ~/[0-9]+%/;
        if (percentMatch.match(output))
        {
            var matched = percentMatch.matched(0);
            ret[1] = Std.parseInt(matched.substr(0, matched.length - 1));
        }
        if (output.indexOf("AC Power") != -1 || output.indexOf("charging") != -1)
            ret[0] = 1;
        pmset.close();
    }
    catch (e:Dynamic) {}
    #end
    return ret;
}

public function spaceNum(i:Int, digs:Int):String
{
    var ret = "";
    for (id in 0...digs)
    {
        ret = " " + Std.string(Std.int(i / (Math.pow(10, id))) % 10) + ret;
    }
    return ret.substr(1);
}

function setUpDays(group:FlxGroup, offx, offy) {
    group.forEachExists(function(a)
    {
        group.remove(a);
        a.destroy();
    });

    var temp;
    var now = Date.now();
    var dayOfWeek = now.getDay();
    var month = now.getMonth() + 1;
    var day = now.getDate();
    var year = now.getFullYear();

    temp = new FlxText(offx, offy - 1, 114, "", 16);
    temp.setFormat(Paths.font("BIOSNormal.ttf"), 16, 0xFF000000, 'center');
    if (month < 10)
    {
        temp.text += "0 " + Std.string(month);
    }
    else
    {
        temp.text += spaceNum(month, 2);
    }
    temp.text += "  /  " + spaceNum(year, 4);
    temp.antialiasing = false;
    //removeSpacers(temp, 15);
    group.add(temp);

    var dayOffset = dayOfWeek + 1 - day + 7 * Math.ceil(day / 7) - 7;
    while (dayOffset < 0)
    {
        dayOffset += 7;
    }
    if (dayOffset + DateTools.getMonthDays(now) > 35)
    {
        calendar.loadGraphic(Paths.image('menus/bios/calendartall'));
    }
    else
    {
        calendar.loadGraphic(Paths.image('menus/bios/calendar'));
    }

    for (i in dayOffset...dayOffset + DateTools.getMonthDays(now))
    {
        temp = new FlxText(offx + 1 + (16 * (i % 7)), offy + 31 + 16 * Std.int(i / 7), 16, Std.string(i - dayOffset + 1), 16);
        var col = 0xFF303030;
        if (i % 7 == 0)
        {
            col = 0xFF780000;
        }
        else if (i % 7 == 6)
        {
            col = 0xFF000080;
        }
        if (i - dayOffset + 1 == day)
        {
            dayIndicator.x = (16 * (i % 7)) + 2 + offx;
            dayIndicator.y = (16 * Std.int(i / 7)) + 33 + offy;
        }
        temp.setFormat(Paths.font("BIOSSmall.ttf"), 16, col, 'center');
        temp.antialiasing = false;
        group.add(temp);
    }
}

public inline function fadeShitIn(sprite:Dynamic)
{
    sprite.alpha = 0;
    FlxTween.tween(sprite, {alpha: 1}, 0.25);
}

public inline function hideAll(sprite:Dynamic)
{
    sprite.alpha = 0;
}

public inline function fadeShitOut(sprite:FlxSprite)
{
    FlxTween.cancelTweensOf(sprite);
    FlxTween.tween(sprite, {alpha: 0}, 0.25);
}

public inline function moveShitIn(sprite:FlxSprite)
{
    FlxTween.tween(sprite, {y: sprite.y + 16}, 0.25);
}

public function shittyForEach(objs, func) {
    for (i=>o in objs) {
        if (o =! null ) func(o);
        else trace('FUUUCKKK'); break;
    }
}