var vend:FunkinSprite;
var path = 'stages/jammi room/bgBoppers/';

function create() {
    //if(curSong == 'jammin'){
        vend = new FunkinSprite(1585, 1010, Paths.image(path + 'eepy vendie'));
        vend.scale.set(1.2, 1.2);
        vend.updateHitbox();
        vend.addAnim('idle', 'eepy vendie idle', 24, false, false, null, 300, 530, 1);
        vend.addAnim('huh whuh', 'eepy vendie huh', 16, false, true, null, 272, 485, 0);
        insert(members.indexOf(back)+1, vend);
        dad.alpha = 0.4;
    //}
}