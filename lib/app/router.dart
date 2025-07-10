import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quran_app/pages/home_page.dart';
import 'package:quran_app/pages/main_page.dart';
import 'package:quran_app/pages/splash_screen.dart';
import 'package:quran_app/pages/surah_page.dart';
import 'package:quran_app/pages/quran_menu_page.dart';


class Routes {
  static const splash = '/splash';
  static const home = '/home';
  static const surah = '/surah';
}

final router = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: Routes.splash,
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: Routes.home,
      builder: (context, state) => const MainPage(),
    ),
    GoRoute(
      path: '${Routes.surah}/:id',
      builder: (context, state) {
        final id = int.tryParse(state.pathParameters['id'] ?? '1') ?? 1;
        return SurahPage(surahId: id);
      },
    ),
  ],
);
