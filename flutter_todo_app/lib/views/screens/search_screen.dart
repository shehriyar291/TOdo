import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/todo_model.dart';
import '../../viewmodels/todo_viewmodel.dart';
import '../../utils/app_colors.dart';
import '../widgets/todo_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/loading_widget.dart';
import '../../routes/app_routes.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();

  List<Todo> _results = [];
  bool _isLoading = false;
  String? _error;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    _debounce?.cancel();
    if (_controller.text.trim().isEmpty) {
      setState(() {
        _results = [];
        _isLoading = false;
        _error = null;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 400), _search);
  }

  Future<void> _search() async {
    final query = _controller.text.trim();
    if (query.isEmpty) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final results = await context
          .read<TodoViewModel>()
          .service
          .fetchTodos(search: query);
      setState(() => _results = results);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: TextField(
          controller: _controller,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Search todos...',
            border: InputBorder.none,
            hintStyle: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 16,
            ),
            suffixIcon: _controller.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear_rounded),
                    onPressed: () {
                      _controller.clear();
                      setState(() {
                        _results = [];
                        _error = null;
                      });
                    },
                  )
                : null,
          ),
          style: TextStyle(
            fontSize: 16,
            color: isDark ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const LoadingWidget();

    if (_error != null) {
      return Center(
        child: Text(_error!, style: const TextStyle(color: AppColors.error)),
      );
    }

    if (_controller.text.trim().isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.search_rounded,
        title: 'Search todos',
        subtitle: 'Type to search by title or description',
      );
    }

    if (_results.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.search_off_rounded,
        title: 'No results',
        subtitle: 'No todos match "${_controller.text}"',
      );
    }

    return ListView.builder(
      itemCount: _results.length,
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemBuilder: (context, index) {
        final todo = _results[index];
        return TodoCard(
          todo: todo,
          onToggle: () async {
            await context.read<TodoViewModel>().toggleComplete(todo);
            _search();
          },
          onDelete: () async {
            await context.read<TodoViewModel>().deleteTodo(todo.id);
            _search();
          },
          onEdit: () => Navigator.pushNamed(
            context,
            AppRoutes.editTodo,
            arguments: todo,
          ).then((_) => _search()),
        );
      },
    );
  }
}
