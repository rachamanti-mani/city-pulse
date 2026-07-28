import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../services/settings_service.dart';
import '../dialogs/language_dialog.dart';
import '../dialogs/location_dialog.dart';

class SettingsCard extends StatelessWidget {
  const SettingsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsService>();

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          // Change Location
          ListTile(
            leading: const Icon(
              Icons.location_on,
              color: Colors.blue,
            ),
            title: const Text(
              "Change Location",
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            subtitle: Text(settings.location),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () async {
              final city = await showDialog<String>(
                context: context,
                builder: (_) => LocationDialog(
                  currentLocation: settings.location,
                ),
              );

              if (city != null) {
                context.read<SettingsService>().setLocation(city);
              }
            },
          ),

          const Divider(height: 1),

          // Dark Mode
          SwitchListTile(
            secondary: const Icon(
              Icons.dark_mode,
              color: Colors.blue,
            ),
            title: const Text(
              "Dark Mode",
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            value: settings.darkMode,
            onChanged: (value) {
              context.read<SettingsService>().setDarkMode(value);
            },
          ),

          const Divider(height: 1),

          // Language
          ListTile(
            leading: const Icon(
              Icons.language,
              color: Colors.blue,
            ),
            title: const Text(
              "Language",
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            subtitle: Text(settings.language),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () async {
              final language = await showDialog<String>(
                context: context,
                builder: (_) =>  LanguageDialog(
                  currentLanguage: settings.language,
                ),
              );

              if (language != null) {
                context.read<SettingsService>().setLanguage(language);
              }
            },
          ),

          const Divider(height: 1),

          // Notifications
          SwitchListTile(
            secondary: const Icon(
              Icons.notifications,
              color: Colors.blue,
            ),
            title: const Text(
              "Notifications",
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            value: settings.notifications,
            onChanged: (value) {
              context.read<SettingsService>().setNotifications(value);
            },
          ),
        ],
      ),
    );
  }
}