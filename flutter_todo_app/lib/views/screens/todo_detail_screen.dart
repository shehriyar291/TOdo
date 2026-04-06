import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/todo_model.dart';
import '../../models/category_model.dart';
import '../../viewmodels/todo_viewmodel.dart';
import '../../utils/app_colors.dart';
import '../../utils/helpers.dart';
import '../../routes/app_routes.dart';
import '../widgets/priority_badge.dart';

class TodoDetailScreen extends StatelessWidget {
  const TodoDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final todo = ModalRoute.of(context)!.settings.arguments as Todo;
    final categoryColor = CategoryModel.getCategoryColor(todo.category);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final overdue = isOverdue(todo.dueDate, todo.isCompleted);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── Colored header ──────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: categoryColor,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_rounded, color: Colors.white),
                onPressed: () => Navigator.pushNamed(
                  context,
                  AppRoutes.editTodo,
                  arguments: todo,
                ).then((_) => Navigator.pop(context)),
              ),
              IconButton(
                icon: const Icon(Icons.delete_rounded, color: Colors.white),
                onPressed: () => _confirmDelete(context, todo.id),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              title: Hero(
                tag: 'todo-title-${todo.id}',
                child: Material(
                  color: Colors.transparent,
                  child: Text(
                    todo.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      categoryColor,
                      categoryColor.withOpacity(0.7),
                    ],
                  ),
                ),
                child: Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.all(60),
                    child: Icon(
                      CategoryModel.getCategoryIcon(todo.category),
                      size: 80,
                      color: Colors.white.withOpacity(0.2),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── Content ──────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status chip
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: todo.isCompleted
                              ? AppColors.success.withOpacity(0.1)
                              : AppColors.warning.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              todo.isCompleted
                                  ? Icons.check_circle_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              size: 14,
                              color: todo.isCompleted
                                  ? AppColors.success
                                  : AppColors.warning,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              todo.isCompleted ? 'Completed' : 'Pending',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                                color: todo.isCompleted
                                    ? AppColors.success
                                    : AppColors.warning,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      PriorityBadge(priority: todo.priority),
                    ],
                  ),

                  if (todo.description.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    _DetailSection(
                      icon: Icons.notes_rounded,
                      title: 'Description',
                      child: Text(
                        todo.description,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: isDark
                                  ? Colors.white70
                                  : AppColors.textSecondary,
                              height: 1.6,
                            ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),

                  // Info grid
                  Row(
                    children: [
                      Expanded(
                        child: _InfoTile(
                          icon: CategoryModel.getCategoryIcon(todo.category),
                          iconColor: categoryColor,
                          label: 'Category',
                          value: todo.category,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _InfoTile(
                          icon: Icons.calendar_today_rounded,
                          iconColor: overdue ? AppColors.error : AppColors.primary,
                          label: 'Due Date',
                          value: todo.dueDate == null
                              ? 'No due date'
                              : overdue
                                  ? 'Overdue - ${formatDate(todo.dueDate)}'
                                  : formatDate(todo.dueDate),
                          valueColor: overdue ? AppColors.error : null,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: _InfoTile(
                          icon: Icons.access_time_rounded,
                          iconColor: AppColors.textSecondary,
                          label: 'Created',
                          value: formatDate(todo.createdAt),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _InfoTile(
                          icon: Icons.update_rounded,
                          iconColor: AppColors.textSecondary,
                          label: 'Updated',
                          value: formatDate(todo.updatedAt),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.read<TodoViewModel>().toggleComplete(todo);
          Navigator.pop(context);
        },
        icon: Icon(todo.isCompleted
            ? Icons.radio_button_unchecked_rounded
            : Icons.check_circle_rounded),
        label: Text(todo.isCompleted ? 'Mark Pending' : 'Mark Done'),
        backgroundColor:
            todo.isCompleted ? AppColors.warning : AppColors.success,
        foregroundColor: Colors.white,
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Todo'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true && context.mounted) {
      await context.read<TodoViewModel>().deleteTodo(id);
      if (context.mounted) Navigator.pop(context);
    }
  }
}

class _DetailSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget child;

  const _DetailSection({
    required this.icon,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: AppColors.textSecondary),
            const SizedBox(width: 6),
            Text(
              title,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2C2C2C) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 18),
          const SizedBox(height: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: valueColor ??
                      (isDark ? Colors.white : AppColors.textPrimary),
                ),
          ),
        ],
      ),
    );
  }
}
