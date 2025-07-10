import 'package:flutter/material.dart';
import 'package:quran_app/pages/live_stream_page.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

class LiveStreamCard extends StatelessWidget {
  final String type;
  const LiveStreamCard({required this.type, super.key});

  @override
  Widget build(BuildContext context) {
    final title = type == 'makkah' ? 'Makkah' : 'Madinah';
    final imageAsset = type == 'makkah'
        ? 'assets/png/mecca.png'
        : 'assets/png/medinah.png';

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => LiveStreamPage(type: type),
          ),
        );
      },
      child: Card(
        color: Colors.blue.shade50,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: SizedBox(
          height: 100,
          child: Stack(
            children: [
              // 🔹 Main content (icon + title)
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      imageAsset,
                      width: 40,
                      height: 40,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      title,
                      style: const TextStyle(fontSize: 14, color: Colors.black),
                    ),
                  ],
                ),
              ),

              // 🔴 "LIVE" banner in top-left
              Positioned(
                top: 8,
                left: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.redAccent,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'LIVE',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
