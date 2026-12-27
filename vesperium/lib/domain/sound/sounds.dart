/// What can be heard underneath a screen, round after round.
///
/// [key] is the name of the sound file, without its ending.
enum Ambience {
  title('title'),
  vestibule('vestibule'),
  readingRoom('reading_room'),
  catalogueRoom('catalogue_room'),
  bindery('bindery'),
  study('study'),
  seventhFloor('seventh_floor'),
  ending('ending');

  const Ambience(this.key);

  final String key;

  String get asset => 'assets/audio/ambience/$key.ogg';
}

/// Short sounds. Each goes with something that can also be seen, so nothing
/// is lost without sound.
enum SoundEffect {
  press,
  page,
  satchel,
  close,
  door,
  locked,
  step,
  found,
  noted,
  move,
  lamp,
  wrong,
  solved,
  thread,
  pen,
  bell;

  String get asset => 'assets/audio/effects/$name.ogg';
}
