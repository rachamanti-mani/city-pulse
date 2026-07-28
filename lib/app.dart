import 'package:flutter/material.dart';

import 'config/app_theme.dart';
import 'screens/auth/auth_wrapper.dart';
import 'package:provider/provider.dart';
import 'services/settings_service.dart';

class CityPulseApp extends StatelessWidget {
  const CityPulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "City Pulse",
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,

      themeMode: context.watch<SettingsService>().darkMode
          ? ThemeMode.dark
          : ThemeMode.light,

      home: const AuthWrapper(),
    );
  }
}