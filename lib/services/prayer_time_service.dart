import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import '../models/prayer_times.dart';

Future<PrayerTime> fetchPrayerTimesFromAPI() async {
  LocationPermission permission = await Geolocator.checkPermission();

  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }

  if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
    print("❌ User denied location. Using fallback Tashkent location.");
    return fetchPrayerTimesFallback();
  }

  final position = await Geolocator.getCurrentPosition(
    desiredAccuracy: LocationAccuracy.high,
  );

  final lat = position.latitude;
  final lng = position.longitude;

  final url = Uri.parse(
    'https://api.aladhan.com/v1/timings?latitude=$lat&longitude=$lng&method=3&school=1',
  );

  final res = await http.get(url);
  if (res.statusCode == 200) {
    final json = jsonDecode(res.body);
    return PrayerTime.fromJson(json);
  } else {
    throw Exception('Failed to load prayer times');
  }
}

Future<PrayerTime> fetchPrayerTimesFallback() async {
  final url = Uri.parse(
    'https://api.aladhan.com/v1/timings?latitude=41.26465&longitude=69.21627&method=3&school=1', // Tashkent
  );

  final res = await http.get(url);
  if (res.statusCode == 200) {
    final json = jsonDecode(res.body);
    return PrayerTime.fromJson(json);
  } else {
    throw Exception('Failed to load fallback prayer times');
  }
}
