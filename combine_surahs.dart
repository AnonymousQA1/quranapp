import 'dart:io';
import 'dart:convert';

void main() async {
  final dir = Directory('assets/surahs');
  if (!dir.existsSync()) {
    print("❌ Papka topilmadi: assets/surahs");
    return;
  }

  final files = dir
      .listSync()
      .whereType<File>()
      .where((file) => file.path.endsWith('.json'))
      .toList()
    ..sort((a, b) {
      // FILENAME ICHIDAN RAQAMNI OLISH: masalan assets/surahs/001.json → 1
      final aNum = int.parse(RegExp(r'(\d+)').firstMatch(a.path)!.group(1)!);
      final bNum = int.parse(RegExp(r'(\d+)').firstMatch(b.path)!.group(1)!);
      return aNum.compareTo(bNum);
    });

  final List<Map<String, dynamic>> allSurahs = [];

  for (final file in files) {
    final content = await file.readAsString();
    final data = jsonDecode(content);
    allSurahs.add(data);
  }

  final outputFile = File('assets/quran_arabic.json');
  await outputFile.writeAsString(JsonEncoder.withIndent('  ').convert(allSurahs));

  print('✅ 114 ta sura to‘g‘ri tartibda birlashtirildi: assets/quran_arabic.json');
}

