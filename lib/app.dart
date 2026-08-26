import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'screens/auth/auth_wrapper.dart';

class CityPulseApp extends StatelessWidget {
  const CityPulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "City Pulse",
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,

        themeMode: ThemeMode.system,

      home: const AuthWrapper(),
    );
  }
}