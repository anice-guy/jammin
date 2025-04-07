function postCreate(){

	switch (PlayState.SONG.meta.name) {
		case "Jammin'":
			logo = new FlxSprite(1280, -180).loadGraphic(Paths.image('SillyP/jammibk'));
            logo.scale.set(0.6, 0.6);
            logo.alpha = 0;
            add(logo);

            FlxTween.tween(logo, { x: 390, alpha: 1}, 1, { ease: FlxEase.sineInOut });
		case "pushin'":
				logo = new FlxSprite(1280, 0).loadGraphic(Paths.image('SillyP/jammibk'));
				logo.scale.set(0.6, 0.6);
				logo.alpha = 0;
				add(logo);
	
				FlxTween.tween(logo, { x: 590, alpha: 1}, 1, { ease: FlxEase.sineInOut });
		case "emptinus":
					logo = new FlxSprite(1280, 100).loadGraphic(Paths.image('SillyP/jammibk'));
					logo.scale.set(0.6, 0.6);
					logo.alpha = 0;
					add(logo);
		
					FlxTween.tween(logo, { x: 440, alpha: 1}, 1, { ease: FlxEase.sineInOut });
	}
}