class Surah {
  final int id;
  final String name;
  final List<Ayah> ayahs;

  Surah({required this.id, required this.name, required this.ayahs});

  factory Surah.fromJson(Map<String, dynamic> json) {
    final versesMap = json['verse'] as Map<String, dynamic>;

    final ayahs = versesMap.entries.map((entry) {
      final verseNumber = int.parse(entry.key.split('_')[1]);
      return Ayah(number: verseNumber, text: entry.value, translation: '');
    }).toList();

    return Surah(
      id: int.parse(json['index']),
      name: json['name'],
      ayahs: ayahs,
    );
  }
}

class Ayah {
  final int number;
  final String text;
  final String translation;

  Ayah({required this.number, required this.text, required this.translation});
}



