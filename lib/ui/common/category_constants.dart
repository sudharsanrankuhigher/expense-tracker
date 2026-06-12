import 'package:flutter/material.dart';

class CategoryInfo {
  final String name;
  final IconData icon;
  final Color color;

  const CategoryInfo({
    required this.name,
    required this.icon,
    required this.color,
  });
}

const List<CategoryInfo> kCategories = [
  CategoryInfo(
      name: 'Food', icon: Icons.fastfood, color: Color(0xFFF59E0B)), // Amber
  CategoryInfo(
      name: 'Transport',
      icon: Icons.directions_car,
      color: Color(0xFF3B82F6)), // Blue
  CategoryInfo(
      name: 'Shopping',
      icon: Icons.shopping_bag,
      color: Color(0xFFEC4899)), // Pink
  CategoryInfo(
      name: 'EMI',
      icon: Icons.account_balance_wallet,
      color: Color(0xFF8B5CF6)), // Violet
  CategoryInfo(
      name: 'Rent', icon: Icons.home, color: Color(0xFF10B981)), // Emerald
  CategoryInfo(
      name: 'Credit Card',
      icon: Icons.credit_card,
      color: Color(0xFF6366F1)), // Indigo
  CategoryInfo(
      name: 'Insurance',
      icon: Icons.security,
      color: Color(0xFF14B8A6)), // Teal
  CategoryInfo(
      name: 'Salary',
      icon: Icons.attach_money,
      color: Color(0xFF22C55E)), // Green
  CategoryInfo(
      name: 'Zomato Income',
      icon: Icons.delivery_dining,
      color: Color(0xFFEF4444)), // Red
  CategoryInfo(
      name: 'Others',
      icon: Icons.miscellaneous_services,
      color: Color(0xFF64748B)), // Slate
];

CategoryInfo getCategoryInfo(String name) {
  return kCategories.firstWhere(
    (c) => c.name.toLowerCase() == name.toLowerCase(),
    orElse: () => kCategories.last, // 'Others'
  );
}
