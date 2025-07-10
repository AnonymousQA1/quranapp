class PrayerTime {
  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;

  PrayerTime({
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
  });
  factory PrayerTime.fromJson(Map<String, dynamic> json) {
    final timings = json['data']['timings'];

    // Parse times like '03:12 (UTC+5)'
    DateTime parse(String time) {
      final clean = time.split(' ').first;
      final now = DateTime.now();
      final parts = clean.split(':');
      return DateTime(now.year, now.month, now.day, int.parse(parts[0]), int.parse(parts[1]));
    }

    return PrayerTime(
      fajr: parse(timings['Fajr']),
      sunrise: parse(timings['Sunrise']),
      dhuhr: parse(timings['Dhuhr']),
      asr: parse(timings['Asr']),
      maghrib: parse(timings['Maghrib']),
      isha: parse(timings['Isha']),
    );
  }
}

