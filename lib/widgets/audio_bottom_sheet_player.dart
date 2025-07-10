import 'package:flutter/material.dart';

class AudioSettingsBottomSheet extends StatefulWidget {
  final String fromAyah;
  final String toAyah;
  final double speed;
  final int rangeRepeatCount;
  final int verseRepeatCount;
  final ValueChanged<double> onSpeedChanged;
  final ValueChanged<int> onRangeRepeatChanged;
  final ValueChanged<int> onVerseRepeatChanged;

  const AudioSettingsBottomSheet({
    super.key,
    required this.fromAyah,
    required this.toAyah,
    required this.speed,
    required this.rangeRepeatCount,
    required this.verseRepeatCount,
    required this.onSpeedChanged,
    required this.onRangeRepeatChanged,
    required this.onVerseRepeatChanged,
  });

  @override
  State<AudioSettingsBottomSheet> createState() => _AudioSettingsBottomSheetState();
}

class _AudioSettingsBottomSheetState extends State<AudioSettingsBottomSheet> {
  late double _speed;
  late TextEditingController _rangeRepeatController;
  late TextEditingController _verseRepeatController;

  @override
  void initState() {
    super.initState();
    _speed = widget.speed;
    _rangeRepeatController = TextEditingController(text: widget.rangeRepeatCount.toString());
    _verseRepeatController = TextEditingController(text: widget.verseRepeatCount.toString());
  }

  @override
  void dispose() {
    _rangeRepeatController.dispose();
    _verseRepeatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: MediaQuery.of(context).viewInsets,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("🔧 Playback Settings", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),

            // Range display
            Text("▶️ Play Range:"),
            Text("From: ${widget.fromAyah}"),
            Text("To: ${widget.toAyah}"),

            const SizedBox(height: 16),

            // Speed control
            Text("⏩ Playback Speed: ${_speed.toStringAsFixed(1)}x"),
            Slider(
              value: _speed,
              min: 0.5,
              max: 2.0,
              divisions: 15,
              label: "${_speed.toStringAsFixed(1)}x",
              onChanged: (value) {
                setState(() => _speed = value);
                widget.onSpeedChanged(value);
              },
            ),

            const SizedBox(height: 16),

            // Range Repeat
            Text("🔁 Range Repeat (0 = infinite):"),
            TextField(
              controller: _rangeRepeatController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: "Enter number of repetitions",
                border: OutlineInputBorder(),
              ),
              onChanged: (val) {
                final intVal = int.tryParse(val) ?? 0;
                widget.onRangeRepeatChanged(intVal);
              },
            ),

            const SizedBox(height: 16),

            // Verse Repeat
            Text("🔂 Verse Repeat (0 = infinite):"),
            TextField(
              controller: _verseRepeatController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: "Enter number of repetitions",
                border: OutlineInputBorder(),
              ),
              onChanged: (val) {
                final intVal = int.tryParse(val) ?? 0;
                widget.onVerseRepeatChanged(intVal);
              },
            ),

            const SizedBox(height: 24),

            Align(
              alignment: Alignment.center,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text("Close Settings"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
