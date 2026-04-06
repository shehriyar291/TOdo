import '../models/todo_model.dart';
import 'api_service.dart';

class TodoService {
  final ApiService _api;

  TodoService({ApiService? apiService}) : _api = apiService ?? ApiService();

  ApiService get api => _api;

  /// Fetch todos with optional filters.
  Future<List<Todo>> fetchTodos({
    String? category,
    String? status,
    String? search,
  }) async {
    final params = <String, String>{};
    if (category != null && category.isNotEmpty) params['category'] = category;
    if (status != null && status.isNotEmpty) params['status'] = status;
    if (search != null && search.isNotEmpty) params['search'] = search;

    final data = await _api.get('/todos', queryParams: params);

    final List<dynamic> list = data is List
        ? data
        : (data is Map && data['todos'] is List)
            ? data['todos'] as List
            : (data is Map && data['data'] is List)
                ? data['data'] as List
                : [];

    return list.map((e) => Todo.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Fetch a single todo by id.
  Future<Todo> fetchTodoById(String id) async {
    final data = await _api.get('/todos/$id');
    final Map<String, dynamic> json = data is Map<String, dynamic>
        ? data
        : (data as Map).cast<String, dynamic>();
    return Todo.fromJson(json);
  }

  /// Create a new todo.
  Future<Todo> createTodo(Map<String, dynamic> data) async {
    final result = await _api.post('/todos', data);
    final Map<String, dynamic> json = result is Map<String, dynamic>
        ? result
        : (result as Map).cast<String, dynamic>();
    // Backend may wrap the created todo in a 'todo' or 'data' key
    if (json.containsKey('todo')) {
      return Todo.fromJson(json['todo'] as Map<String, dynamic>);
    }
    if (json.containsKey('data')) {
      return Todo.fromJson(json['data'] as Map<String, dynamic>);
    }
    return Todo.fromJson(json);
  }

  /// Update an existing todo.
  Future<Todo> updateTodo(String id, Map<String, dynamic> data) async {
    final result = await _api.put('/todos/$id', data);
    final Map<String, dynamic> json = result is Map<String, dynamic>
        ? result
        : (result as Map).cast<String, dynamic>();
    if (json.containsKey('todo')) {
      return Todo.fromJson(json['todo'] as Map<String, dynamic>);
    }
    if (json.containsKey('data')) {
      return Todo.fromJson(json['data'] as Map<String, dynamic>);
    }
    return Todo.fromJson(json);
  }

  /// Delete a todo by id.
  Future<void> deleteTodo(String id) async {
    await _api.delete('/todos/$id');
  }

  /// Fetch category summary (name + count).
  Future<List<Map<String, dynamic>>> fetchCategories() async {
    final data = await _api.get('/todos/categories');
    if (data is List) {
      return data.cast<Map<String, dynamic>>();
    }
    if (data is Map && data['categories'] is List) {
      return (data['categories'] as List).cast<Map<String, dynamic>>();
    }
    return [];
  }

  /// Fetch aggregate stats (total, completed, pending, etc.).
  Future<Map<String, dynamic>> fetchStats() async {
    final data = await _api.get('/todos/stats');
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return data.cast<String, dynamic>();
    return {};
  }
}
