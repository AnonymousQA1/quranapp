import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:rxdart/rxdart.dart';
import '../helpers/duration_state.dart'; // import if external

class AudioProgressBar extends StatelessWidget {
  final AudioPlayer audioPlayer;

  const AudioProgressBar({super.key, required this.audioPlayer});

  Stream<DurationState> get _durationStateStream =>
      Rx.combineLatest3<Duration, Duration, Duration?, DurationState>(
        audioPlayer.positionStream,
        audioPlayer.bufferedPositionStream,
        audioPlayer.durationStream,
            (position, bufferedPosition, totalDuration) => DurationState(
          progress: position,
          buffered: bufferedPosition,
          total: totalDuration ?? Duration.zero,
        ),
      );

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DurationState>(
      stream: _durationStateStream,
      builder: (context, snapshot) {
        final durationState = snapshot.data;
        final progress = durationState?.progress ?? Duration.zero;
        final buffered = durationState?.buffered ?? Duration.zero;
        final total = durationState?.total ?? Duration.zero;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            children: [
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 3,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
                  overlayShape: const RoundSliderOverlayShape(overlayRadius: 10),
                  activeTrackColor: Colors.teal,
                  inactiveTrackColor: Colors.teal.shade100,
                  thumbColor: Colors.teal,
                ),
                child: Slider(
                  min: 0.0,
                  max: total.inMilliseconds.toDouble(),
                  value: progress.inMilliseconds.clamp(0, total.inMilliseconds).toDouble(),
                  onChanged: (value) {
                    audioPlayer.seek(Duration(milliseconds: value.toInt()));
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _formatDuration(progress),
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  Text(
                    _formatDuration(total),
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
