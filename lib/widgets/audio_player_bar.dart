import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'audio_progress_bar.dart';

class AudioPlayerBar extends StatelessWidget {
  final String reciterName;
  final String surahAyahLabel;
  final VoidCallback onPrevious;
  final VoidCallback onPlayPause;
  final VoidCallback onNext;
  final bool isPlaying;
  final VoidCallback onSettings;
  final AudioPlayer audioPlayer;

  const AudioPlayerBar({
    super.key,
    required this.reciterName,
    required this.surahAyahLabel,
    required this.onPrevious,
    required this.onPlayPause,
    required this.onNext,
    required this.isPlaying,
    required this.onSettings,
    required this.audioPlayer,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Reciter and surah info
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(reciterName, style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(surahAyahLabel,
                        style: TextStyle(color: Colors.grey[600], fontSize: 10)),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.more_vert),
                onPressed: onSettings,
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Progress bar
          AudioProgressBar(audioPlayer: audioPlayer),

          // Controls
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.skip_previous),
                onPressed: onPrevious,
              ),
              IconButton(
                icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow),
                onPressed: onPlayPause,
                iconSize: 32,
              ),
              IconButton(
                icon: const Icon(Icons.skip_next),
                onPressed: onNext,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
