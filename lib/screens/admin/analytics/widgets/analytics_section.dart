import 'package:flutter/material.dart';

class AnalyticsSection extends StatelessWidget {
  final String title;

  final List<AnalyticsItem> items;

  const AnalyticsSection({
    super.key,
    required this.title,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 18),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            ...items.map(
                  (item) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  children: [

                    Icon(
                      item.icon,
                      color: item.color,
                      size: 22,
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Text(
                        item.label,
                        style: const TextStyle(
                          fontSize: 16,
                        ),
                      ),
                    ),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: item.color.withValues(alpha: 0.12),
                        borderRadius:
                        BorderRadius.circular(30),
                      ),
                      child: Text(
                        item.value.toString(),
                        style: TextStyle(
                          color: item.color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AnalyticsItem {
  final String label;

  final int value;

  final IconData icon;

  final Color color;

  const AnalyticsItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });
}