import 'dart:async';
import 'dart:convert';
import 'dart:ui';
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'notification_settings_page.dart';

class PrayerCalendarPage extends StatefulWidget {
  const PrayerCalendarPage({super.key});

  @override
  State<PrayerCalendarPage> createState() => _PrayerCalendarPageState();
}

class _PrayerCalendarPageState extends State<PrayerCalendarPage> {
  List<dynamic> _prayerData = [];
  bool _isLoading = true;
  String? _error;
  Position? _position;
  String? _cityName;

  late PageController _pageController;
  late Timer _bgTimer;
  late Timer _countdownTimer;
  int _initialPageIndex = 5000;
  int get _dayOffset => _pageController.hasClients ? _pageController.page!.round() - _initialPageIndex : 0;
  DateTime get _currentDate => DateTime.now().add(Duration(days: _dayOffset));
  bool _isNight = false;
  DateTime? _sunrise;
  DateTime? _maghrib;
  Map<String, String> _prayerCountdowns = {};

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _initialPageIndex);
    _initLocationAndLoad();
    _bgTimer = Timer.periodic(const Duration(minutes: 1), (_) => _updateBackground());
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) => _updateCountdown());
  }

  @override
  void dispose() {
    _pageController.dispose();
    _bgTimer.cancel();
    _countdownTimer.cancel();
    super.dispose();
  }

  void _updateBackground() {
    final now = DateTime.now();
    if (_sunrise != null && _maghrib != null) {
      final isNightNow = now.isAfter(_maghrib!) || now.isBefore(_sunrise!);
      if (_isNight != isNightNow) {
        setState(() => _isNight = isNightNow);
      }
    }
  }

  void _updateCountdown() {
    if (_prayerData.isEmpty) return;

    final now = DateTime.now();
    final todayStr = DateFormat('dd-MM-yyyy').format(now);
    final todayData = _prayerData.firstWhere(
          (day) => day['date']['gregorian']['date'] == todayStr,
      orElse: () => null,
    );

    if (todayData == null) return;

    final timings = todayData['timings'];
    final prayerTimes = [
      {'name': 'Bomdod', 'time': _parseTime(timings['Fajr'])},
      {'name': 'Quyosh', 'time': _parseTime(timings['Sunrise'])},
      {'name': 'Peshin', 'time': _parseTime(timings['Dhuhr'])},
      {'name': 'Asr', 'time': _parseTime(timings['Asr'])},
      {'name': 'Shom', 'time': _parseTime(timings['Maghrib'])},
      {'name': 'Xufton', 'time': _parseTime(timings['Isha'])},
    ];

    // Clear previous countdowns
    _prayerCountdowns.clear();

    // Find the next upcoming prayer only
    DateTime? nextPrayerTime;
    String nextPrayerName = '';

    for (var prayer in prayerTimes) {
      final prayerTime = prayer['time'] as DateTime;
      final prayerName = prayer['name'] as String;

      if (now.isBefore(prayerTime)) {
        nextPrayerTime = prayerTime;
        nextPrayerName = prayerName;
        break; // Stop at the first upcoming prayer
      }
    }

    // If no prayers left today, get first prayer of tomorrow
    if (nextPrayerTime == null) {
      final tomorrow = now.add(const Duration(days: 1));
      final tomorrowStr = DateFormat('dd-MM-yyyy').format(tomorrow);
      final tomorrowData = _prayerData.firstWhere(
            (day) => day['date']['gregorian']['date'] == tomorrowStr,
        orElse: () => null,
      );

      if (tomorrowData != null) {
        final tomorrowTimings = tomorrowData['timings'];
        nextPrayerTime = _parseTime(tomorrowTimings['Fajr']).add(const Duration(days: 1));
        nextPrayerName = 'Bomdod';
      }
    }

    // Calculate countdown only for the next prayer
    if (nextPrayerTime != null) {
      final difference = nextPrayerTime.difference(now);
      if (!difference.isNegative) {
        final hours = difference.inHours;
        final minutes = difference.inMinutes % 60;
        final seconds = difference.inSeconds % 60;

        String countdown;
        if (hours > 0) {
          countdown = '-${hours}h ${minutes}m ${seconds}s';
        } else {
          countdown = '-${minutes}m ${seconds}s';
        }

        _prayerCountdowns[nextPrayerName] = countdown;
      }
    }

    setState(() {});
  }

  Future<void> _initLocationAndLoad() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) throw 'Location service disabled';

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
          throw 'Location permission denied';
        }
      }

      final position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      setState(() => _position = position);

      await _loadPrayerTimes(position.latitude, position.longitude);

      final placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
      if (placemarks.isNotEmpty) {
        setState(() {
          _cityName = placemarks.first.locality;
        });
      }
    } catch (e) {
      setState(() => _error = 'Xatolik: $e');
    } finally {
      _updateBackground();
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadPrayerTimes(double lat, double lon) async {
    final prefs = await SharedPreferences.getInstance();
    final cacheKey = 'prayer_times_${lat.toStringAsFixed(2)}_${lon.toStringAsFixed(2)}';
    final cacheTimeKey = '${cacheKey}_time';

    // Check if we have cached data less than 24 hours old
    final cachedTime = prefs.getInt(cacheTimeKey) ?? 0;
    final now = DateTime.now();
    final cacheAge = now.millisecondsSinceEpoch - cachedTime;

    if (cacheAge < 24 * 60 * 60 * 1000) { // 24 hours in milliseconds
      final cachedData = prefs.getString(cacheKey);
      if (cachedData != null) {
        final json = jsonDecode(cachedData);
        setState(() => _prayerData = json);
        _setTodaysSunriseMaghrib();
        return;
      }
    }

    // Fetch fresh data for current month and next month
    final allData = <dynamic>[];

    for (int monthOffset = 0; monthOffset < 2; monthOffset++) {
      final targetDate = DateTime(now.year, now.month + monthOffset, 1);
      final url = Uri.parse(
        'https://api.aladhan.com/v1/calendar?latitude=$lat&longitude=$lon&method=14&school=1&month=${targetDate.month}&year=${targetDate.year}',
      );

      final response = await http.get(url);
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final List<dynamic> timings = json['data'];
        allData.addAll(timings);
      } else {
        throw 'API error: ${response.statusCode}';
      }
    }

    // Cache the data
    await prefs.setString(cacheKey, jsonEncode(allData));
    await prefs.setInt(cacheTimeKey, now.millisecondsSinceEpoch);

    setState(() => _prayerData = allData);
    _setTodaysSunriseMaghrib();
  }

  void _setTodaysSunriseMaghrib() {
    final now = DateTime.now();
    final todayStr = DateFormat('dd-MM-yyyy').format(now);
    final todayData = _prayerData.firstWhere(
          (day) => day['date']['gregorian']['date'] == todayStr,
      orElse: () => null,
    );
    if (todayData != null) {
      final t = todayData['timings'];
      _sunrise = _parseTime(t['Sunrise']);
      _maghrib = _parseTime(t['Maghrib']);
    }
  }

  DateTime _parseTime(String timeString) {
    final cleaned = timeString.split(' ').first;
    final parts = cleaned.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, hour, minute);
  }

  String getUzbekWeekdayName(DateTime date) {
    const days = ['Dushanba', 'Seshanba', 'Chorshanba', 'Payshanba', 'Juma', 'Shanba', 'Yakshanba'];
    return days[date.weekday - 1];
  }

  Widget _buildPrayerRow(String label, String time, IconData icon, {String? countdown}) {
    final bool isUpcoming = countdown != null && countdown.isNotEmpty;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: isUpcoming ? ImageFilter.blur(sigmaX: 10, sigmaY: 10) : ImageFilter.blur(sigmaX: 0, sigmaY: 0),
          child: Container(
            decoration: isUpcoming ? BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Colors.white.withOpacity(0.15),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.white.withOpacity(0.1),
                  blurRadius: 15,
                  spreadRadius: 2,
                  offset: const Offset(0, 4),
                ),
              ],
            ) : BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Colors.transparent,
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => NotificationSettingsPage(prayerName: label),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: isUpcoming ? BoxDecoration(
                        color: Colors.white.withOpacity(0.25),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.white.withOpacity(0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ) : null,
                      child: Icon(
                          icon,
                          color: isUpcoming ? Colors.white : Colors.white70,
                          size: 20
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Row(
                        children: [
                          Text(
                              label,
                              style: GoogleFonts.lato(
                                fontSize: 18,
                                color: Colors.white,
                              )
                          ),
                          if (countdown != null && countdown.isNotEmpty) ...[
                            const SizedBox(width: 15),
                              Text(
                                countdown,
                                style: GoogleFonts.lato(
                                  fontSize: 11,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.5,
                                ),
                              ),

                          ],
                        ],
                      ),
                    ),
                    Text(
                        time.substring(0, 5),
                        style: GoogleFonts.lato(
                          fontSize: 18,
                          color: Colors.white,
                        )
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: isUpcoming ? BoxDecoration(
                        color: Colors.white.withOpacity(0.25),
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.white.withOpacity(0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ) : null,
                      child: Icon(
                        Icons.notifications,
                        color: isUpcoming ? Colors.white : Colors.white70,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDayPage(DateTime date) {
    final selectedStr = DateFormat('dd-MM-yyyy').format(date);
    final visibleDay = _prayerData.firstWhere(
          (day) => day['date']['gregorian']['date'] == selectedStr,
      orElse: () => null,
    );

    if (visibleDay == null) {
      return const Center(
        child: Text('Maʼlumot topilmadi', style: TextStyle(color: Colors.white)),
      );
    }

    final timings = visibleDay['timings'];
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                onPressed: () {
                  _pageController.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                },
              ),
              Expanded(
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () async {
                        final now = DateTime.now();
                        final picked = await showCupertinoModalPopup<DateTime>(
                          context: context,
                          builder: (context) => Container(
                            height: 250,
                            color: Colors.white,
                            child: CupertinoDatePicker(
                              initialDateTime: date,
                              mode: CupertinoDatePickerMode.dateAndTime,
                              onDateTimeChanged: (pickedDate) {
                                final offset = pickedDate.difference(DateTime.now()).inDays;
                                _pageController.animateToPage(
                                  _initialPageIndex + offset,
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              },
                            ),
                          ),
                        );
                      },
                      child: Column(
                        children: [
                          Text('${DateFormat('d MMMM', 'uz').format(date)} / ${date.day == DateTime.now().day ? 'Bugun' : getUzbekWeekdayName(date)}',
                              style: GoogleFonts.lato(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                          const SizedBox(height: 4),
                          Text(() {
                            final hijri = visibleDay['date']['hijri'];
                            return '${hijri['day']} ${hijri['month']['en']} ${hijri['year']}';
                          }(), style: GoogleFonts.lato(fontSize: 13, color: Colors.white70)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.arrow_forward_ios, color: Colors.white),
                onPressed: () {
                  _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _buildPrayerRow('Bomdod', timings['Fajr'], Icons.brightness_3,
                  countdown: date.day == DateTime.now().day ? _prayerCountdowns['Bomdod'] : null),
              _buildPrayerRow('Quyosh', timings['Sunrise'], Icons.wb_sunny,
                  countdown: date.day == DateTime.now().day ? _prayerCountdowns['Quyosh'] : null),
              _buildPrayerRow('Peshin', timings['Dhuhr'], Icons.sunny,
                  countdown: date.day == DateTime.now().day ? _prayerCountdowns['Peshin'] : null),
              _buildPrayerRow('Asr', timings['Asr'], Icons.sunny_snowing,
                  countdown: date.day == DateTime.now().day ? _prayerCountdowns['Asr'] : null),
              _buildPrayerRow('Shom', timings['Maghrib'], Icons.nights_stay,
                  countdown: date.day == DateTime.now().day ? _prayerCountdowns['Shom'] : null),
              _buildPrayerRow('Xufton', timings['Isha'], Icons.dark_mode,
                  countdown: date.day == DateTime.now().day ? _prayerCountdowns['Xufton'] : null),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text('Namoz Vaqtlari', style: GoogleFonts.lato()),
        actions: <Widget> [
          IconButton(
              onPressed: (){
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(AwesomeSnackbarContent(
                    title: 'Tez kunda',
                    message: "Namoz vaqtlarini ulashish imkoni paydo bo'ladi",
                    contentType: ContentType.warning) as SnackBar);
              },
              icon: const Icon(Icons.share)
          )
        ],

        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: _isNight
                ? [Colors.indigo.shade900, Colors.black]
                : [Colors.lightBlue.shade300, Colors.blue.shade700],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.white))
            : _error != null
            ? Center(child: Text(_error!, style: const TextStyle(color: Colors.white)))
            : SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_cityName != null)
                Padding(
                  padding: const EdgeInsets.only(left: 16.0, top: 8),
                  child: Text(_cityName!, style: GoogleFonts.lato(color: Colors.white, fontSize: 16)),
                ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemBuilder: (_, index) {
                    final date = DateTime.now().add(Duration(days: index - _initialPageIndex));
                    return _buildDayPage(date);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


extension on int {
  get inDays => null;
}