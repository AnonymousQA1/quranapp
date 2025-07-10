class AyahBox {
  final int surah;
  final int ayah;
  final double x, y, width, height;
  final String text;
  final String audio;

  AyahBox({
    required this.surah,
    required this.ayah,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.text,
    required this.audio,
  });

  factory AyahBox.fromJson(Map<String, dynamic> json) => AyahBox(
    surah: json['surah'],
    ayah: json['ayah'],
    x: (json['x'] as num).toDouble(),
    y: (json['y'] as num).toDouble(),
    width: (json['width'] as num).toDouble(),
    height: (json['height'] as num).toDouble(),
    text: json['text'],
    audio: json['audio'],
  );
}
