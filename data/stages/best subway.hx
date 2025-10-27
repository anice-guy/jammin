// code from week 3's stage (philly.hx)

var isMoving:Bool = false;
var loops:Int = 3;
var isFinishing:Bool = false;
var cooldown:Int = 0;

function create() {
	train.moves = true; 
	trainSound = FlxG.sound.load(Paths.sound("trainSound"));
    trainSound.volume = 2;
    trainStart();
}

function beatHit(curBeat:Int) {
	if (!isMoving) cooldown += 1;

	if (curBeat % 8 == 4 && FlxG.random.bool(30) && !isMoving && cooldown > 16 && !trainSound.playing) {
		cooldown = FlxG.random.int(-4, 0);
		trainStart();
	}
}

function update(elapsed:Float) {
	if (isMoving) {
		updateTrainPos();
	}
}

function trainStart() {
	isMoving = true;
	if (!trainSound.playing)
		trainSound.play(true);
}

var startedMoving:Bool = false;

function updateTrainPos() {
	startedMoving = trainSound.time >= 660;

	if (startedMoving) {
		train.velocity.x = -2500 * 24;
		if (train.x < 3200 && !isFinishing) {
			train.x = 12200;
			loops -= 1;

			if (loops <= 0)
				isFinishing = true;
		}

		if (train.x < -14800 && isFinishing)
			trainReset();
	}
}

function trainReset() {
	train.x = 19600;
	isMoving = false;
	loops = 3;
	isFinishing = false;
	startedMoving = false;
	train.velocity.x = 0;
}