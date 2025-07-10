import 'dart:async';
import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/prayer_time_provider.dart';

class BannerCard extends ConsumerStatefulWidget {
  const BannerCard({super.key});

  @override
  ConsumerState<BannerCard> createState() => _BannerCardState();
}

class _BannerCardState extends ConsumerState<BannerCard> {
  late Timer _timer;
  late DateTime _now;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final asyncTimes = ref.watch(prayerTimeProvider);

    return asyncTimes.when(
      data: (pt) {
        final list = [
          MapEntry('Bomdod', pt.fajr),
          MapEntry('Quyosh', pt.sunrise),
          MapEntry('Peshin', pt.dhuhr),
          MapEntry('Asr', pt.asr),
          MapEntry('Shom', pt.maghrib),
          MapEntry('Xufton', pt.isha),
        ];

        MapEntry<String, DateTime>? current;
        MapEntry<String, DateTime> next;
        String remainStr;

        if (_now.isBefore(pt.fajr)) {
          next = MapEntry('Fajr', pt.fajr);
          remainStr = 'Ishaa ends in';
        } else if (_now.isBefore(pt.sunrise)) {
          next = MapEntry('Sunrise', pt.sunrise);
          remainStr = 'Fajr ends in';
        } else if (_now.isBefore(pt.dhuhr)) {
          next = MapEntry('Dhuhr', pt.dhuhr);
          remainStr = 'Dhuhr starts in';
        } else if (_now.isBefore(pt.asr)) {
          next = MapEntry('Asr', pt.asr);
          remainStr = 'Dhuhr ends in';
        } else if (_now.isBefore(pt.maghrib)) {
          next = MapEntry('Maghrib', pt.maghrib);
          remainStr = 'Asr ends in';
        } else if (_now.isBefore(pt.isha)) {
          next = MapEntry('Isha', pt.isha);
          remainStr = 'Maghrib ends in';
        } else {
          next = MapEntry('Fajr', pt.fajr.add(const Duration(days: 1)));
          remainStr = 'Isha ends in';
        }

        final remaining = next.value.difference(_now);
        final hours = remaining.inHours;
        final minutes = remaining.inMinutes.remainder(60).toString().padLeft(2, '0');
        final seconds = remaining.inSeconds.remainder(60).toString().padLeft(2, '0');

        final remainingTimetext = hours > 0
            ? '${hours}h ${minutes}m ${seconds}s'
            : '${minutes}m ${seconds}s';

        final name = next.key;
        final timeStr = DateFormat('HH:mm').format(next.value);
        final gregorian = DateFormat('dd MMMM yyyy', 'uz').format(_now);
        final hijri = HijriCalendar.now();
        final hijriDateStr = '${hijri.hDay} ${hijri.longMonthName} ${hijri.hYear}';

        return LayoutBuilder(
          builder: (context, constraints) {
            // This makes the banner responsive to available space
            final availableWidth = constraints.maxWidth;
            final bannerHeight = availableWidth * 0.4; // 40% of width for aspect ratio

            return ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                width: double.infinity, // Fill available width
                height: bannerHeight.clamp(160.0, 250.0), // Min 160, Max 250
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Container(
                        decoration: const BoxDecoration(
                          image: DecorationImage(
                            image: AssetImage('assets/png/banner_image.png'),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: Container(
                        color: Colors.black.withOpacity(0.4),
                      ),
                    ),
                    Positioned.fill(
                      child: Container(
                        alignment: Alignment.center,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              name,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: availableWidth * 0.05, // Responsive font size
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              timeStr,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: availableWidth * 0.08, // Responsive font size
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 12,
                      bottom: 12,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            gregorian,
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: availableWidth * 0.03, // Responsive font
                                fontWeight: FontWeight.bold
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            hijriDateStr,
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: availableWidth * 0.03, // Responsive font
                                fontWeight: FontWeight.bold
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      right: 12,
                      bottom: 12,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            remainStr,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: availableWidth * 0.03, // Responsive font
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            remainingTimetext,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: availableWidth * 0.035, // Slightly larger
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
      loading: () => LayoutBuilder(
        builder: (context, constraints) {
          final availableWidth = constraints.maxWidth;
          final bannerHeight = availableWidth * 0.4;

          return ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              width: double.infinity,
              height: bannerHeight.clamp(160.0, 250.0),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Container(
                      decoration: const BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage('assets/png/banner_image.png'),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: Container(
                      color: Colors.black.withOpacity(0.4),
                    ),
                  ),
                  const Positioned.fill(
                    child: Center(
                      child: CircularProgressIndicator(
                        color: Colors.teal,
                      ),
                    ),
                  )
                ],
              ),
            ),
          );
        },
      ),
      error: (e, _) => LayoutBuilder(
        builder: (context, constraints) {
          final availableWidth = constraints.maxWidth;
          final bannerHeight = availableWidth * 0.4;

          return SizedBox(
            width: double.infinity,
            height: bannerHeight.clamp(160.0, 250.0),
            child: Center(child: Text('Xatolik: $e')),
          );
        },
      ),
    );
  }
}