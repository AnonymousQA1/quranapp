import 'dart:io';
import 'package:google_ml_kit/google_ml_kit.dart';
import '../models/ayah_box.dart';

class OCRAyahDetector {
  static Future<List<TextBlock>> detectArabicText(File imageFile) async {
    final inputImage = InputImage.fromFile(imageFile);
    final textRecognizer = TextRecognizer();
    final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);
    textRecognizer.close();
    return recognizedText.blocks;
  }

  static List<AyahBox> convertToAyahBoxes(List<TextBlock> blocks, int surahNumber) {
    return blocks.asMap().entries.map((entry) {
      final index = entry.key;
      final block = entry.value;
      final rect = block.boundingBox;

      return AyahBox(
        surah: surahNumber,
        ayah: index + 1,
        x: rect.left.toDouble(),
        y: rect.top.toDouble(),
        width: rect.width.toDouble(),
        height: rect.height.toDouble(),
        text: block.text,
        audio: _generateAudioUrl(surahNumber, index + 1),
      );
    }).toList();
  }

  static String _generateAudioUrl(int surah, int ayah) {
    final surahStr = surah.toString().padLeft(3, '0');
    final ayahStr = ayah.toString().padLeft(3, '0');
    return 'https://verses.quran.com/Abdul_Basit/Murattal/mp3/$surahStr$ayahStr.mp3';
  }
}
