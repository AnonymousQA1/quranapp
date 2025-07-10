class PageMeta {
  final int page;
  final int juz;
  final String surah;

  PageMeta({required this.page, required this.juz, required this.surah});

  factory PageMeta.fromJson(Map<String, dynamic> json) {
    return PageMeta(
      page: json['page'],
      juz: json['juz'],
      surah: json['surah'],
    );
  }
}
