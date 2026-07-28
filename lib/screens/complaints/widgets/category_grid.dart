import 'package:flutter/material.dart';

import 'category_card.dart';

class CategoryGrid extends StatelessWidget {
  final String selectedCategory;
  final ValueChanged<String> onCategorySelected;

  const CategoryGrid({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    final categories = [
      {
        "title": "Road Damage",
        "icon": Icons.add_road,
      },
      {
        "title": "Street Light",
        "icon": Icons.lightbulb,
      },
      {
        "title": "Garbage",
        "icon": Icons.delete,
      },
      {
        "title": "Water Leakage",
        "icon": Icons.water_drop,
      },
      {
        "title": "Electricity",
        "icon": Icons.flash_on,
      },
      {
        "title": "Traffic Signal",
        "icon": Icons.traffic,
      },
      {
        "title": "Tree Fallen",
        "icon": Icons.park,
      },
      {
        "title": "Stray Animals",
        "icon": Icons.pets,
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: categories.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.15,
      ),
      itemBuilder: (context, index) {
        final category = categories[index];
        final title = category["title"] as String;

        return CategoryCard(
          title: title,
          icon: category["icon"] as IconData,
          isSelected: selectedCategory == title,
          onTap: () {
            onCategorySelected(title);
          },
        );
      },
    );
  }
}