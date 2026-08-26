import 'package:flutter/material.dart';

import 'complaint_form_screen.dart';

class ComplaintCategoryScreen extends StatelessWidget {
  const ComplaintCategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final categories = [
      {
        "title": "Road Damage",
        "icon": Icons.construction,
        "color": Colors.orange,
      },
      {
        "title": "Garbage",
        "icon": Icons.delete,
        "color": Colors.green,
      },
      {
        "title": "Street Light",
        "icon": Icons.lightbulb,
        "color": Colors.amber,
      },
      {
        "title": "Water Supply",
        "icon": Icons.water_drop,
        "color": Colors.blue,
      },
      {
        "title": "Electricity",
        "icon": Icons.electric_bolt,
        "color": Colors.deepPurple,
      },
      {
        "title": "Traffic",
        "icon": Icons.traffic,
        "color": Colors.red,
      },
      {
        "title": "Parking",
        "icon": Icons.local_parking,
        "color": Colors.indigo,
      },
      {
        "title": "Public Property",
        "icon": Icons.location_city,
        "color": Colors.teal,
      },
      {
        "title": "Stray Animal",
        "icon": Icons.pets,
        "color": Colors.brown,
      },
      {
        "title": "Others",
        "icon": Icons.more_horiz,
        "color": Colors.grey,
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Select Category"),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: categories.length,
        gridDelegate:
        const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: .95,
          crossAxisSpacing: 15,
          mainAxisSpacing: 15,
        ),
        itemBuilder: (context, index) {
          final item = categories[index];

          return InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ComplaintFormScreen(
                    category: item["title"] as String,
                  ),
                ),
              );
            },
            child: Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  mainAxisAlignment:
                  MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor:
                      (item["color"] as Color)
                          .withValues(alpha: .15),
                      child: Icon(
                        item["icon"] as IconData,
                        color: item["color"] as Color,
                        size: 32,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      item["title"] as String,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}