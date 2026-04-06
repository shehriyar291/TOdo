import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';

class CategoryModel {
  final String name;
  final Color color;
  final IconData icon;
  final int count;

  const CategoryModel({
    required this.name,
    required this.color,
    required this.icon,
    this.count = 0,
  });

  static IconData getCategoryIcon(String name) {
    switch (name.toLowerCase()) {
      case 'work':
        return Icons.work_rounded;
      case 'personal':
        return Icons.person_rounded;
      case 'shopping':
        return Icons.shopping_cart_rounded;
      case 'health':
        return Icons.favorite_rounded;
      case 'education':
        return Icons.school_rounded;
      default:
        return Icons.label_rounded;
    }
  }

  static Color getCategoryColor(String name) {
    switch (name.toLowerCase()) {
      case 'work':
        return AppColors.work;
      case 'personal':
        return AppColors.personal;
      case 'shopping':
        return AppColors.shopping;
      case 'health':
        return AppColors.health;
      case 'education':
        return AppColors.education;
      default:
        return AppColors.other;
    }
  }

  static List<CategoryModel> get allCategories {
    return AppConstants.categories
        .map(
          (name) => CategoryModel(
            name: name,
            color: getCategoryColor(name),
            icon: getCategoryIcon(name),
          ),
        )
        .toList();
  }

  CategoryModel copyWithCount(int count) {
    return CategoryModel(name: name, color: color, icon: icon, count: count);
  }
}
