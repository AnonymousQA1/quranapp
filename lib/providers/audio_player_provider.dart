import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../models/audio_playback_settings.dart';

final audioPlayerProvider = Provider<AudioPlayer>((ref) {
  final player = AudioPlayer();
  ref.onDispose(() => player.dispose());
  return player;
});

final currentAyahProvider = StateProvider<({String surahName, int surah, int ayah})?>((ref) => null);

final audioSettingsProvider = StateProvider<AudioPlaybackSettings>((ref) => AudioPlaybackSettings());
