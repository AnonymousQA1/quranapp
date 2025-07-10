import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../models/quran_model.dart';

final quranProvider = FutureProvider<List<Surah>>((ref) async {
  final jsonString = await rootBundle.loadString('assets/quran_arabic.json');
  final List<dynamic> jsonData = json.decode(jsonString);

  return jsonData.map((surah) => Surah.fromJson(surah)).toList();
});


