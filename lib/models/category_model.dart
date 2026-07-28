import 'package:flutter/material.dart';

class CategoryModel {
  final String title;
  final IconData icon;
  final String placeType;
  final Color color;

  const CategoryModel({
    required this.title,
    required this.icon,
    required this.placeType,
    this.color = Colors.blue,
  });
}