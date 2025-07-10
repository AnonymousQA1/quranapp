import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:http/http.dart' as http;
import '../models/prayer_times.dart';

final prayerTimeProvider = FutureProvider<PrayerTime>((ref) async {
  final now = DateTime.now();
  final url = Uri.parse(
    'https://api.aladhan.com/v1/calendar'
        '?latitude=41.26465'
        '&longitude=69.21627'
        '&method=14'
        '&school=1'
        '&month=${now.month}'
        '&year=${now.year}',
  );

  final response = await http.get(url);

  if (response.statusCode == 200) {
    final data = response.body;
    final decoded = await compute(jsonDecode, data);
    final todayIndex = now.day - 1;
    final timings = decoded['data'][todayIndex]['timings'];

    DateTime parse(String time) {
      final clean = time.split(' ')[0]; // Remove (UTC) or (GMT+5) etc.
      final parts = clean.split(':');
      return DateTime(
        now.year,
        now.month,
        now.day,
        int.parse(parts[0]),
        int.parse(parts[1]),
      );
    }

    return PrayerTime(
      fajr: parse(timings['Fajr']),
      sunrise: parse(timings['Sunrise']),
      dhuhr: parse(timings['Dhuhr']),
      asr: parse(timings['Asr']),
      maghrib: parse(timings['Maghrib']),
      isha: parse(timings['Isha']),
    );
  } else {
    throw Exception('Failed to load prayer times');
  }
});
