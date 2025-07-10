import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../providers/quran_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../models/quran_model.dart';


class SurahPage extends HookConsumerWidget {
  final int surahId;

  const SurahPage({super.key, required this.surahId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quran = ref.watch(quranProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('surah'.tr()),
      ),
      body: quran.when(
        data: (surahs) {
          final surah = surahs.firstWhere((s) => s.id == surahId);
          return ListView.builder(
            itemCount: surah.ayahs.length,
            itemBuilder: (context, index) {
              final ayah = surah.ayahs[index];
              return ListTile(
                title: Text(ayah.text),
                subtitle: Text(ayah.translation),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('error_loading_quran'.tr())),
      ),
    );
  }
}
