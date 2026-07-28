import 'package:flutter/material.dart';

class LocationDialog extends StatefulWidget {
  final String currentLocation;

  const LocationDialog({
    super.key,
    required this.currentLocation,
  });

  @override
  State<LocationDialog> createState() => _LocationDialogState();
}

class _LocationDialogState extends State<LocationDialog> {
  late String selectedCity;

  final List<String> cities = [
    "Bapatla",
    "Guntur",
    "Vijayawada",
    "Visakhapatnam",
    "Hyderabad",
  ];

  @override
  void initState() {
    super.initState();
    selectedCity = widget.currentLocation;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Select City"),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: cities.length,
          itemBuilder: (context, index) {
            return RadioListTile<String>(
              title: Text(cities[index]),
              value: cities[index],
              groupValue: selectedCity,
              onChanged: (value) {
                setState(() {
                  selectedCity = value!;
                });
              },
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context, selectedCity);
          },
          child: const Text("Save"),
        ),
      ],
    );
  }
}