import 'package:flutter/material.dart';

class PlaybackSettingsSheet extends StatefulWidget {
  const PlaybackSettingsSheet({super.key});

  @override
  State<PlaybackSettingsSheet> createState() => _PlaybackSettingsSheetState();
}

class _PlaybackSettingsSheetState extends State<PlaybackSettingsSheet> {
  // Range example: from Ayah 191 to 200 of Ali Imran
  String fromAyah = "Ali Imron: 191";
  String toAyah = "Ali Imron: 200";

  double playbackSpeed = 1.0;

  bool rangeRepeatEnabled = false;
  String rangeRepeatCount = "∞";

  bool verseRepeatEnabled = false;
  String verseRepeatCount = "∞";

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: MediaQuery.of(context).viewInsets,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 16),

            const Text(
              '🔊 Playback Settings',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),

            // Range info
            _sectionTitle("Ayah Range"),
            Text("From: $fromAyah"),
            const SizedBox(height: 4),
            Text("To: $toAyah"),

            const SizedBox(height: 20),

            // Playback speed slider
            _sectionTitle("Playback Speed (${playbackSpeed.toStringAsFixed(1)}x)"),
            Slider(
              min: 0.5,
              max: 2.0,
              divisions: 6,
              label: "${playbackSpeed.toStringAsFixed(1)}x",
              value: playbackSpeed,
              onChanged: (value) {
                setState(() {
                  playbackSpeed = value;
                });
              },
            ),

            const SizedBox(height: 24),

            // Range repeat toggle
            _sectionTitle("Range Repeat"),
            Row(
              children: [
                Switch(
                  value: rangeRepeatEnabled,
                  onChanged: (val) {
                    setState(() {
                      rangeRepeatEnabled = val;
                      if (!val) rangeRepeatCount = "∞";
                    });
                  },
                ),
                const Text("Repeat the full range"),
                const Spacer(),
                if (rangeRepeatEnabled)
                  SizedBox(
                    width: 60,
                    child: TextField(
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      decoration: const InputDecoration(
                        hintText: "∞",
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      onChanged: (val) {
                        setState(() {
                          rangeRepeatCount = val.isEmpty ? "∞" : val;
                        });
                      },
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 16),

            // Verse repeat toggle
            _sectionTitle("Verse Repeat"),
            Row(
              children: [
                Switch(
                  value: verseRepeatEnabled,
                  onChanged: (val) {
                    setState(() {
                      verseRepeatEnabled = val;
                      if (!val) verseRepeatCount = "∞";
                    });
                  },
                ),
                const Text("Repeat each verse"),
                const Spacer(),
                if (verseRepeatEnabled)
                  SizedBox(
                    width: 60,
                    child: TextField(
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      decoration: const InputDecoration(
                        hintText: "∞",
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      onChanged: (val) {
                        setState(() {
                          verseRepeatCount = val.isEmpty ? "∞" : val;
                        });
                      },
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 24),

            // Done button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  // Optional: return settings to parent
                },
                child: const Text("Save & Close"),
              ),
            ),

            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(
          title,
          style: const TextStyle(
              fontWeight: FontWeight.w600, fontSize: 16),
        ),
      ),
    );
  }
}
