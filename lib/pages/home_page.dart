import 'package:flutter/material.dart';
import 'package:quran_app/widgets/banner_card.dart';
import 'package:quran_app/widgets/qibla_card.dart';
import 'package:quran_app/widgets/tasbeh_card.dart';
import 'package:quran_app/widgets/live_stream_card.dart';
import 'package:quran_app/widgets/taqvim_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Quran Tarteel',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.teal,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const BannerCard(),
          const SizedBox(height: 12),
          const QiblaCard(),
          const SizedBox(height: 12),
          const TasbehCard(),
          const SizedBox(height: 12),

          /// 🟪 Live streams in a Row that fills the width evenly
          Row(
            children: const [
              Expanded(child: LiveStreamCard(type: 'makkah')),
              SizedBox(width: 12),
              Expanded(child: LiveStreamCard(type: 'madinah')),
            ],
          ),

          const SizedBox(height: 12),
          const PrayerTimesCard(),
        ],
      ),
    );
  }
}



