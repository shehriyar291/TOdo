import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/todo_viewmodel.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_constants.dart';
import '../../routes/app_routes.dart';
import '../widgets/todo_card.dart';
import '../widgets/stats_card.dart';
import '../widgets/loading_widget.dart';
import '../widgets/empty_state.dart';
import '../widgets/category_chip.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TodoViewModel>().loadTodos();
    });
  }

  Future<void> _refresh() async {
    await context.read<TodoViewModel>().loadTodos();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<TodoViewModel>(
        builder: (context, vm, _) {
          return RefreshIndicator(
            onRefresh: _refresh,
            color: AppColors.primary,
            child: CustomScrollView(
              slivers: [
                // ── SliverAppBar ────────────────────────────────────────
                SliverAppBar(
                  expandedHeight: 120,
                  floating: true,
                  snap: true,
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  flexibleSpace: FlexibleSpaceBar(
                    titlePadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                    title: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            '✅ TodoApp',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.search_rounded,
                              color: AppColors.primary),
                          onPressed: () =>
                              Navigator.pushNamed(context, AppRoutes.search),
                        ),
                        IconButton(
                          icon: const Icon(Icons.category_rounded,
                              color: AppColors.primary),
                          onPressed: () =>
                              Navigator.pushNamed(context, AppRoutes.categories),
                        ),
                        IconButton(
                          icon: const Icon(Icons.settings_rounded,
                              color: AppColors.primary),
                          onPressed: () =>
                              Navigator.pushNamed(context, AppRoutes.settings),
                        ),
                      ],
                    ),
                  ),
                ),

                // ── Stats row ───────────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: StatsCard(
                            label: 'Total',
                            count: vm.totalCount,
                            color: AppColors.primary,
                            icon: Icons.list_alt_rounded,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: StatsCard(
                            label: 'Done',
                            count: vm.completedCount,
                            color: AppColors.success,
                            icon: Icons.check_circle_rounded,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: StatsCard(
                            label: 'Pending',
                            count: vm.pendingCount,
                            color: AppColors.warning,
                            icon: Icons.pending_actions_rounded,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 20)),

                // ── Status filter chips ─────────────────────────────────
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 44,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: ['All', 'Today', 'Upcoming', 'Completed']
                          .map((filter) => Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text(filter),
                                  selected: vm.selectedFilter == filter,
                                  selectedColor: AppColors.primary,
                                  labelStyle: TextStyle(
                                    color: vm.selectedFilter == filter
                                        ? Colors.white
                                        : AppColors.textSecondary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                  onSelected: (_) => vm.setFilter(filter),
                                ),
                              ))
                          .toList(),
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 10)),

                // ── Category filter chips ───────────────────────────────
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 44,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        // "All" category
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () => vm.setCategory(null),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: vm.selectedCategory == null
                                    ? AppColors.primary
                                    : AppColors.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: AppColors.primary.withOpacity(
                                      vm.selectedCategory == null ? 1 : 0.3),
                                  width: 1.5,
                                ),
                              ),
                              child: Text(
                                'All',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: vm.selectedCategory == null
                                      ? Colors.white
                                      : AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                        ),
                        ...AppConstants.categories.map(
                          (cat) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: CategoryChip(
                              category: cat,
                              isSelected: vm.selectedCategory == cat,
                              onTap: () => vm.setCategory(
                                  vm.selectedCategory == cat ? null : cat),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 12)),

                // ── Todo list ───────────────────────────────────────────
                if (vm.isLoading)
                  const SliverFillRemaining(child: LoadingWidget())
                else if (vm.error != null)
                  SliverFillRemaining(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.wifi_off_rounded,
                                size: 56, color: AppColors.error),
                            const SizedBox(height: 16),
                            Text(
                              vm.error!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: AppColors.error),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: _refresh,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else if (vm.filteredTodos.isEmpty)
                  SliverFillRemaining(
                    child: EmptyStateWidget(
                      icon: Icons.check_circle_outline_rounded,
                      title: 'No todos found',
                      subtitle: vm.selectedFilter == 'Completed'
                          ? 'Complete some tasks first!'
                          : 'Tap + to add your first todo',
                    ),
                  )
                else
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final todo = vm.filteredTodos[index];
                        return TodoCard(
                          todo: todo,
                          onToggle: () => vm.toggleComplete(todo),
                          onDelete: () => _confirmDelete(context, vm, todo.id),
                          onEdit: () => Navigator.pushNamed(
                            context,
                            AppRoutes.editTodo,
                            arguments: todo,
                          ).then((_) => vm.loadTodos()),
                        );
                      },
                      childCount: vm.filteredTodos.length,
                    ),
                  ),

                const SliverToBoxAdapter(child: SizedBox(height: 80)),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.addTodo)
            .then((_) => context.read<TodoViewModel>().loadTodos()),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Todo'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, TodoViewModel vm, String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Todo'),
        content: const Text('Are you sure you want to delete this todo?'),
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
      await vm.deleteTodo(id);
    }
  }
}
