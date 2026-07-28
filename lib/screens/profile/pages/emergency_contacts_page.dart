import 'package:flutter/material.dart';

import '../../../data/emergency_contacts.dart';
import '../widgets/emergency_contact_card.dart';
import 'package:url_launcher/url_launcher.dart';

class EmergencyContactsPage extends StatelessWidget {
  const EmergencyContactsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Emergency Contacts"),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.only(top: 10, bottom: 20),
        itemCount: emergencyContacts.length,
        itemBuilder: (context, index) {
          final contact = emergencyContacts[index];

          return EmergencyContactCard(
            contact: contact,
            onCall: () async {
              final Uri phoneUri = Uri(
                scheme: 'tel',
                path: contact.number,
              );

              try {
                await launchUrl(phoneUri);
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Unable to open the phone app."),
                  ),
                );
              }
            },
          );
        },
      ),
    );
  }
}