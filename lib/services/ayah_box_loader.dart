import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/ayah_box.dart'; // If you created AyahBox model in a separate file

Future<Map<String, List<AyahBox>>> loadAyahBoxes() async {
  final jsonString = await rootBundle.loadString('assets/data/full_quran_meta.json');
  final Map<String, dynamic> decoded = jsonDecode(jsonString);

  return decoded.map((page, ayahs) {
    final originalList = (ayahs as List).map((e) => AyahBox.fromJson(e)).toList();
    return MapEntry(page, originalList);
  });
}


