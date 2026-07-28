import 'package:flutter/material.dart';
import '../models/emergency_contact.dart';

const List<EmergencyContact> emergencyContacts = [
  EmergencyContact(
    title: "Ambulance",
    number: "108",
    icon: Icons.local_hospital,
  ),

  EmergencyContact(
    title: "Police",
    number: "100",
    icon: Icons.local_police,
  ),

  EmergencyContact(
    title: "Fire",
    number: "101",
    icon: Icons.local_fire_department,
  ),

  EmergencyContact(
    title: "Women Helpline",
    number: "1091",
    icon: Icons.woman,
  ),

  EmergencyContact(
    title: "Child Helpline",
    number: "1098",
    icon: Icons.child_care,
  ),

  EmergencyContact(
    title: "Disaster Management",
    number: "1070",
    icon: Icons.warning_amber_rounded,
  ),
];