String buildAudioUrl(int surah, int ayah, {String reciter = 'Abdul_Basit_Murattal'}) {
  final surahStr = surah.toString().padLeft(3, '0');
  final ayahStr = ayah.toString().padLeft(3, '0');
  return 'https://cdn.everyayah.com/data/$reciter/$surahStr$ayahStr.mp3';
}
