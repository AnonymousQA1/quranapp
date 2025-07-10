import 'dart:convert';
import 'package:http/http.dart' as http;

class QuranAudioService {
  static const String _everyAyahBaseUrl = 'https://everyayah.com/data';
  static const String _defaultReciterFolder = 'Alafasy_64kbps';

  static String buildEveryAyahUrl({
    required int surah,
    required int ayah,
    String reciterFolder = _defaultReciterFolder,
  }) {
    final surahStr = surah.toString().padLeft(3, '0');
    final ayahStr = ayah.toString().padLeft(3, '0');
    return '$_everyAyahBaseUrl/$reciterFolder/${surahStr}${ayahStr}.mp3';
  }

  /// ✅ Optional: Get audio URL from Quran.com API
  static Future<String?> fetchQuranDotComAudioUrl({
    required int reciterId,
    required int surah,
    required int ayah,
  }) async {
    final url = QuranAudioService.buildEveryAyahUrl(surah: 1, ayah: 1);

    try {
      final response = await http.get(url as Uri);
      if (response.statusCode != 200) return null;

      final data = json.decode(response.body);
      final verses = data['verses'] as List;

      final verse = verses.firstWhere(
            (v) => v['verse_number'] == ayah,
        orElse: () => null,
      );

      return verse != null ? verse['audio']['url'] : null;
    } catch (e) {
      print('Audio fetch error: $e');
      return null;
    }
  }
}
