import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:workmanager/workmanager.dart';
import 'app/router.dart';
import 'pages/home_page.dart';
import 'pages/quran_book_page.dart';
import 'pages/surah_page.dart';
import 'services/notification_service.dart';

void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    await NotificationService.init();
    await NotificationService.scheduleAllTodayPrayersFromAPI();
    return Future.value(true);
  });
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await NotificationService.init();

  if (Platform.isAndroid) {
    Workmanager().initialize(
        callbackDispatcher,
        isInDebugMode: false);
    Workmanager().registerPeriodicTask(
      "dailyPrayerTasks",
      "schedulePrayers",
      frequency: const Duration(hours: 24),
      initialDelay: const Duration(minutes: 1),
      constraints: Constraints(
        networkType: NetworkType.connected,
      ),
    );
  } else {
    // iOS → fallback: schedule once per app open
    await NotificationService.scheduleAllTodayPrayersFromAPI();
  }


  runApp(
    ProviderScope(
      child: EasyLocalization(
        path: 'assets/translations',
        startLocale: const Locale('uz'),
        supportedLocales: const [
          Locale('uz', 'UZ'),
          Locale('en', 'US'),
          Locale('ru', 'RU'),
        ],
        fallbackLocale: const Locale('uz', 'UZ'),
        child: const MyApp(),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Quran Tarteel',
      routerConfig: router,
      localizationsDelegates: context.localizationDelegates,
      locale: context.locale,
      supportedLocales: context.supportedLocales,
      debugShowCheckedModeBanner: false,
    );
  }
}
