import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/router/app_router.dart';
import 'core/theme/elvano_theme.dart';
class ElvanoApp extends StatelessWidget {
  const ElvanoApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'ELVANO STATION', debugShowCheckedModeBanner: false,
    theme: ElvanoTheme.dark, routerConfig: appRouter,
    locale: const Locale('id', 'ID'),
    supportedLocales: const [Locale('id', 'ID'), Locale('en', 'US')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
  );
}
