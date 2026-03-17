import 'package:flutter/material.dart';

// Map known category names (Bengali and English variants) to IconData
IconData categoryIcon(String category) {
  final key = category.trim().toLowerCase();

  if (key.isEmpty) return Icons.inventory_2_outlined;

  if (key.contains('মুদিপণ্য') || key.contains('pantry'))
    return Icons.storefront;
  if (key.contains('মসলা') || key.contains('spice') || key.contains('garnish'))
    return Icons.grain;
  if (key.contains('কাচা') ||
      key.contains('কাচাবাজার') ||
      key.contains('fresh') ||
      key.contains('সবজি') ||
      key.contains('vegetable'))
    return Icons.eco;
  if (key.contains('ফল') || key.contains('ফলমূল') || key.contains('fruit'))
    return Icons.local_grocery_store;

  return Icons.local_mall_outlined;
}
