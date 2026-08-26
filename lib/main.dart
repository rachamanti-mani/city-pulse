import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'services/complaint_service.dart';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  //await FCMService.instance.initialize();

  final complaintService = ComplaintService();
  await complaintService.load();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: complaintService),
      ],
      child: const CityPulseApp(),
    ),
  );
}