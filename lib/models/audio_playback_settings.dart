class AudioPlaybackSettings {
  double speed;
  ({int surah, int ayah})? rangeFrom;
  ({int surah, int ayah})? rangeTo;
  bool rangeRepeat;
  int? rangeRepeatCount;
  bool verseRepeat;
  int? verseRepeatCount;

  AudioPlaybackSettings({
    this.speed = 1.0,
    this.rangeFrom,
    this.rangeTo,
    this.rangeRepeat = false,
    this.rangeRepeatCount,
    this.verseRepeat = false,
    this.verseRepeatCount,
  });
}
