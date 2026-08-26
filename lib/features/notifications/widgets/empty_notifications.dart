import 'package:flutter/material.dart';

import '../../../core/widgets/cp_empty_state.dart';

class EmptyNotifications extends StatelessWidget {
  const EmptyNotifications({super.key});

  @override
  Widget build(BuildContext context) {
    return const CpEmptyState(
      icon: Icons.notifications_none_rounded,
      title: 'No Notifications',
      subtitle: 'You\'ll see important updates about your account, news, events and complaints here.',
    );
  }
}