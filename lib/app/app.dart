import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:quran_app/app/router.dart';
import '../helpers/connection_helper.g.dart';
import '../router.dart';


class App extends ConsumerStatefulWidget {
  const App({super.key});

  @override
  ConsumerState<App> createState() => _AppState();
}

class _AppState  extends ConsumerState<App> {
  @override
  void initState() {
    super.initState();

    ref.listenManual(connectionHelperProvider, (previous, next) {});
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: "Quran Tarteel",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.green),
      supportedLocales:  context.supportedLocales,
      localizationsDelegates: context.localizationDelegates,
      routerConfig: router,

    );
  }
}