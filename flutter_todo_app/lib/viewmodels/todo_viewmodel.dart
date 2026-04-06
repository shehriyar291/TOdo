import 'package:flutter/foundation.dart';
import '../models/todo_model.dart';
import '../services/todo_service.dart';
import '../utils/helpers.dart';

class TodoViewModel extends ChangeNotifier {
  final TodoService _service;

  TodoViewModel({TodoService? service}) : _service = service ?? TodoService();

  List<Todo> _todos = [];
  bool _isLoading = false;
  String? _error;
  String _selectedFilter = 'All';
  String? _selectedCategory;
  Map<String, dynamic>? _stats;

  // ── Public getters ──────────────────────────────────────────────────────────

  List<Todo> get todos => _todos;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get selectedFilter => _selectedFilter;
  String? get selectedCategory => _selectedCategory;
  Map<String, dynamic>? get stats => _stats;

  TodoService get service => _service;

  // ── Filtered list (applied on top of what the server returned) ──────────────

  List<Todo> get filteredTodos {
    return _todos.where((todo) {
      // Category filter
      if (_selectedCategory != null &&
          todo.category.toLowerCase() != _selectedCategory!.toLowerCase()) {
        return false;
      }

      // Date/status filter
      switch (_selectedFilter) {
        case 'Today':
          return isDueToday(todo.dueDate);
        case 'Upcoming':
          if (todo.dueDate == null) return false;
          final now = DateTime.now();
          final today = DateTime(now.year, now.month, now.day);
          final due = DateTime(
              todo.dueDate!.year, todo.dueDate!.month, todo.dueDate!.day);
          return due.isAfter(today);
        case 'Completed':
          return todo.isCompleted;
        default:
          return true;
      }
    }).toList();
  }

  // ── Computed stats from local list ──────────────────────────────────────────

  int get totalCount => _todos.length;
  int get completedCount => _todos.where((t) => t.isCompleted).length;
  int get pendingCount => _todos.where((t) => !t.isCompleted).length;

  // ── Actions ─────────────────────────────────────────────────────────────────

  Future<void> loadTodos({String? category, String? status, String? search}) async {
    _setLoading(true);
    _error = null;
    try {
      _todos = await _service.fetchTodos(
        category: category ?? _selectedCategory,
        status: status,
        search: search,
      );
    } catch (e) {
      _error = _friendlyError(e);
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> addTodo(Map<String, dynamic> data) async {
    try {
      final created = await _service.createTodo(data);
      _todos.insert(0, created);
      notifyListeners();
      return true;
    } catch (e) {
      _error = _friendlyError(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateTodo(String id, Map<String, dynamic> data) async {
    try {
      final updated = await _service.updateTodo(id, data);
      final index = _todos.indexWhere((t) => t.id == id);
      if (index != -1) {
        _todos[index] = updated;
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = _friendlyError(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteTodo(String id) async {
    try {
      await _service.deleteTodo(id);
      _todos.removeWhere((t) => t.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = _friendlyError(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> toggleComplete(Todo todo) async {
    return updateTodo(todo.id, {
      ...todo.toJson(),
      'isCompleted': !todo.isCompleted,
    });
  }

  Future<void> loadStats() async {
    try {
      _stats = await _service.fetchStats();
      notifyListeners();
    } catch (_) {
      // Stats are non-critical – use local counts as fallback
    }
  }

  void setFilter(String filter) {
    if (_selectedFilter == filter) return;
    _selectedFilter = filter;
    notifyListeners();
  }

  void setCategory(String? category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // ── Private helpers ─────────────────────────────────────────────────────────

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  String _friendlyError(Object e) {
    final msg = e.toString();
    if (msg.contains('Failed to connect') || msg.contains('SocketException')) {
      return 'Cannot reach the server. Check your connection.';
    }
    if (msg.contains('404')) return 'Resource not found.';
    return msg.replaceFirst('ApiException(', '').replaceAll(')', '').trim();
  }
}
