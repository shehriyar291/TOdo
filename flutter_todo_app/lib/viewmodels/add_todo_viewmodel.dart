import 'package:flutter/foundation.dart';
import '../services/todo_service.dart';

class AddTodoViewModel extends ChangeNotifier {
  final TodoService _service;

  AddTodoViewModel({TodoService? service}) : _service = service ?? TodoService();

  bool _isLoading = false;
  String? _error;
  bool _success = false;

  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get success => _success;

  /// Creates a new todo when [id] is null, otherwise updates the existing one.
  Future<bool> saveTodo(Map<String, dynamic> data, {String? id}) async {
    _isLoading = true;
    _error = null;
    _success = false;
    notifyListeners();

    try {
      if (id == null) {
        await _service.createTodo(data);
      } else {
        await _service.updateTodo(id, data);
      }
      _success = true;
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('ApiException(', '').replaceAll(')', '').trim();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void reset() {
    _isLoading = false;
    _error = null;
    _success = false;
    notifyListeners();
  }
}
