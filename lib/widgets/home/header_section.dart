import 'package:flutter/material.dart';
import '../../screens/notifications/widgets/notification_badge.dart';
import '../../screens/notifications/notification_screen.dart';
import '../../screens/search/global_search_screen.dart';

class HeaderSection extends StatelessWidget {
  final String location;

  const HeaderSection({
    super.key,
    required this.location,
  });

  String getGreeting() {
    final hour = DateTime.now().hour;

    if (hour < 12) {
      return "Good Morning 👋";
    } else if (hour < 17) {
      return "Good Afternoon ☀️";
    } else if (hour < 21) {
      return "Good Evening 🌇";
    } else {
      return "Good Night 🌙";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              getGreeting(),
              style: const TextStyle(
                fontSize: 17,
                color: Colors.grey,
              ),
            ),
            CircleAvatar(
              radius: 24,
              backgroundColor: const Color(0xFFE3F2FD),
              child: IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const NotificationScreen(),
                    ),
                  );
                },
                icon: const NotificationBadge(),
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        const Text(
          "Manikanta",
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 10),

        Row(
          children: [
            const Icon(
              Icons.location_on,
              color: Colors.red,
              size: 20,
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                location,
                style: const TextStyle(
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => GlobalSearchScreen(),
              ),
            );
          },
          child: AbsorbPointer(
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search City Pulse...",
                prefixIcon: const Icon(Icons.search),
                suffixIcon: const Icon(Icons.tune),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}