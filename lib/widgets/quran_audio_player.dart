import 'package:flutter/material.dart';

class QuranAudioPlayer extends StatefulWidget {
  final String reciterName;
  final String surahName;
  final int ayahNumber;

  const QuranAudioPlayer({
    super.key,
    required this.reciterName,
    required this.surahName,
    required this.ayahNumber,
  });

  @override
  State<QuranAudioPlayer> createState() => _QuranAudioPlayerState();
}

class _QuranAudioPlayerState extends State<QuranAudioPlayer> {
  double _playbackSpeed = 1.0;
  bool _rangeRepeatEnabled = false;
  int? _rangeRepeatCount;
  bool _verseRepeatEnabled = false;
  int? _verseRepeatCount;

  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _toController = TextEditingController();
  final TextEditingController _rangeRepeatController = TextEditingController();
  final TextEditingController _verseRepeatController = TextEditingController();

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    _rangeRepeatController.dispose();
    _verseRepeatController.dispose();
    super.dispose();
  }

  void _showPlaybackSettings() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          top: 16,
          left: 16,
          right: 16,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Playback Range', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextField(
                controller: _fromController,
                decoration: const InputDecoration(labelText: 'From (e.g. Ali Imran:191)'),
              ),
              TextField(
                controller: _toController,
                decoration: const InputDecoration(labelText: 'To (e.g. Ali Imran:200)'),
              ),
              const SizedBox(height: 16),
              const Text('Playback Speed', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Slider(
                value: _playbackSpeed,
                min: 0.5,
                max: 2.0,
                divisions: 6,
                label: '${_playbackSpeed.toStringAsFixed(1)}x',
                onChanged: (value) {
                  setState(() {
                    _playbackSpeed = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                value: _rangeRepeatEnabled,
                title: const Text('Range Repeat'),
                onChanged: (val) {
                  setState(() => _rangeRepeatEnabled = val);
                },
              ),
              if (_rangeRepeatEnabled)
                TextField(
                  controller: _rangeRepeatController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Repeat Count (leave blank for infinite)'),
                ),
              const SizedBox(height: 8),
              SwitchListTile(
                value: _verseRepeatEnabled,
                title: const Text('Verse Repeat'),
                onChanged: (val) {
                  setState(() => _verseRepeatEnabled = val);
                },
              ),
              if (_verseRepeatEnabled)
                TextField(
                  controller: _verseRepeatController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Repeat Count (leave blank for infinite)'),
                ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(widget.reciterName, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('${widget.surahName}:${widget.ayahNumber}', style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),
          IconButton(onPressed: () {}, icon: const Icon(Icons.skip_previous)),
          IconButton(onPressed: () {}, icon: const Icon(Icons.play_arrow)),
          IconButton(onPressed: () {}, icon: const Icon(Icons.skip_next)),
          IconButton(
            onPressed: _showPlaybackSettings,
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
    );
  }
}
