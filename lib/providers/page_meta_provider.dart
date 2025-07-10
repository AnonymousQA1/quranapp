// lib/providers/page_meta_provider.dart

import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../models/page_meta.dart';

final pageMetaProvider = FutureProvider<List<PageMeta>>((ref) async {
  final jsonString = await rootBundle.loadString('assets/data/full_quran_meta.json');
  final List<dynamic> jsonData = jsonDecode(jsonString);
  return jsonData.map((e) => PageMeta.fromJson(e)).toList();
});
