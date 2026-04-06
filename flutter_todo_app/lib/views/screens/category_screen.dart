import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/category_model.dart';
import '../../viewmodels/todo_viewmodel.dart';
import '../../utils/app_constants.dart';
import '../../routes/app_routes.dart';
import '../widgets/custom_app_bar.dart';

class CategoryScreen extends StatelessWidget {
  const CategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: const CustomAppBar(title: 'Categories'),
      body: Consumer<TodoViewModel>(
        builder: (context, vm, _) {
          // Build live category counts from the current todo list
          final counts = <String, int>{};
          for (final cat in AppConstants.categories) {
            counts[cat] = vm.todos
                .where((t) => t.category.toLowerCase() == cat.toLowerCase())
                .length;
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 1.1,
            ),
            itemCount: AppConstants.categories.length,
            itemBuilder: (context, index) {
              final name = AppConstants.categories[index];
              final color = CategoryModel.getCategoryColor(name);
              final icon = CategoryModel.getCategoryIcon(name);
              final count = counts[name] ?? 0;

              return GestureDetector(
                onTap: () {
                  vm.setCategory(name);
                  Navigator.pushNamedAndRemoveUntil(
                      context, AppRoutes.home, (r) => false);
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF2C2C2C) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: color.withOpacity(0.2),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(icon, color: color, size: 28),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        name,
                        style:
                            Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? Colors.white
                                      : const Color(0xFF1A1A2E),
                                ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$count todo${count == 1 ? '' : 's'}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: color,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
