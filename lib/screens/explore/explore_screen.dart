import 'package:flutter/material.dart';

import '../../models/category_model.dart';
import 'category_explorer_screen.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<CategoryModel> categories = const [
      CategoryModel(
        title: "Hospitals",
        icon: Icons.local_hospital,
        placeType: "hospital",
      ),
      CategoryModel(
        title: "Police",
        icon: Icons.local_police,
        placeType: "police",
      ),
      CategoryModel(
        title: "Fire Station",
        icon: Icons.local_fire_department,
        placeType: "fire_station",
      ),
      CategoryModel(
        title: "Transport",
        icon: Icons.directions_bus,
        placeType: "bus_station",
      ),
      CategoryModel(
        title: "Parking",
        icon: Icons.local_parking,
        placeType: "parking",
      ),
      CategoryModel(
        title: "Hotels",
        icon: Icons.hotel,
        placeType: "hotel",
      ),
      CategoryModel(
        title: "Restaurants",
        icon: Icons.restaurant,
        placeType: "restaurant",
      ),
      CategoryModel(
        title: "Pharmacy",
        icon: Icons.local_pharmacy,
        placeType: "pharmacy",
      ),
      CategoryModel(
        title: "Petrol",
        icon: Icons.local_gas_station,
        placeType: "gas_station",
      ),
      CategoryModel(
        title: "Shopping",
        icon: Icons.shopping_bag,
        placeType: "shopping_mall",
      ),
      CategoryModel(
        title: "Tourism",
        icon: Icons.travel_explore,
        placeType: "tourist_attraction",
      ),
      CategoryModel(
        title: "Banks",
        icon: Icons.account_balance,
        placeType: "bank",
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Explore"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.builder(
          itemCount: categories.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.05,
          ),
          itemBuilder: (context, index) {
            final category = categories[index];

            return Card(
              elevation: 4,
              shadowColor: Colors.black12,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CategoryExplorerScreen(
                        title: category.title,
                        placeType: category.placeType,
                        icon: category.icon,
                      ),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: Colors.blue.shade50,
                        child: Icon(
                          category.icon,
                          color: Colors.blue,
                          size: 30,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        category.title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}