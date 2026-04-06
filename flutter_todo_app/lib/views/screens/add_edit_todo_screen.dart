import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/todo_model.dart';
import '../../viewmodels/todo_viewmodel.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_constants.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/loading_widget.dart';

class AddEditTodoScreen extends StatefulWidget {
  const AddEditTodoScreen({super.key});

  @override
  State<AddEditTodoScreen> createState() => _AddEditTodoScreenState();
}

class _AddEditTodoScreenState extends State<AddEditTodoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  String _selectedCategory = AppConstants.categories.first;
  String _selectedPriority = 'Low';
  DateTime? _dueDate;
  bool _isSaving = false;
  bool _initialized = false;

  Todo? get _editingTodo =>
      ModalRoute.of(context)?.settings.arguments as Todo?;

  bool get _isEditing => _editingTodo != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final todo = _editingTodo;
      if (todo != null) {
        _titleController.text = todo.title;
        _descController.text = todo.description;
        _selectedCategory = todo.category;
        _selectedPriority = todo.priority;
        _dueDate = todo.dueDate;
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final data = <String, dynamic>{
      'title': _titleController.text.trim(),
      'description': _descController.text.trim(),
      'category': _selectedCategory,
      'priority': _selectedPriority,
      if (_dueDate != null) 'dueDate': _dueDate!.toIso8601String(),
    };

    final vm = context.read<TodoViewModel>();
    bool success;
    if (_isEditing) {
      success = await vm.updateTodo(_editingTodo!.id, data);
    } else {
      success = await vm.addTodo(data);
    }

    setState(() => _isSaving = false);

    if (!mounted) return;

    if (success) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(vm.error ?? 'Failed to save todo'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: CustomAppBar(
        title: _isEditing ? 'Edit Todo' : 'New Todo',
      ),
      body: _isSaving
          ? const LoadingWidget()
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  // ── Title ───────────────────────────────────────────
                  _SectionLabel(label: 'Title *'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _titleController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      hintText: 'What needs to be done?',
                      prefixIcon: Icon(Icons.title_rounded),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Title is required' : null,
                  ),

                  const SizedBox(height: 20),

                  // ── Description ─────────────────────────────────────
                  _SectionLabel(label: 'Description'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _descController,
                    textCapitalization: TextCapitalization.sentences,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'Add details... (optional)',
                      prefixIcon: Padding(
                        padding: EdgeInsets.only(bottom: 44),
                        child: Icon(Icons.notes_rounded),
                      ),
                      alignLabelWithHint: true,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ── Category ────────────────────────────────────────
                  _SectionLabel(label: 'Category'),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _selectedCategory,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.label_rounded),
                    ),
                    items: AppConstants.categories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) =>
                        setState(() => _selectedCategory = v ?? _selectedCategory),
                  ),

                  const SizedBox(height: 20),

                  // ── Priority ────────────────────────────────────────
                  _SectionLabel(label: 'Priority'),
                  const SizedBox(height: 8),
                  Row(
                    children: AppConstants.priorities.map((p) {
                      final color = p == 'High'
                          ? AppColors.high
                          : p == 'Medium'
                              ? AppColors.medium
                              : AppColors.low;
                      final selected = _selectedPriority == p;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _selectedPriority = p),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: selected
                                    ? color
                                    : color.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: selected
                                      ? color
                                      : color.withOpacity(0.3),
                                ),
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    p == 'High'
                                        ? Icons.keyboard_double_arrow_up_rounded
                                        : p == 'Medium'
                                            ? Icons.remove_rounded
                                            : Icons.keyboard_double_arrow_down_rounded,
                                    color: selected ? Colors.white : color,
                                    size: 20,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    p,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                      color: selected ? Colors.white : color,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 20),

                  // ── Due Date ────────────────────────────────────────
                  _SectionLabel(label: 'Due Date'),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: _pickDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF1E1E1E)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: isDark
                                ? const Color(0xFF3A3A3A)
                                : Colors.grey.shade200),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today_rounded,
                              color: AppColors.primary, size: 20),
                          const SizedBox(width: 12),
                          Text(
                            _dueDate == null
                                ? 'Pick a due date (optional)'
                                : '${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year}',
                            style: TextStyle(
                              color: _dueDate == null
                                  ? AppColors.textSecondary
                                  : (isDark ? Colors.white : AppColors.textPrimary),
                            ),
                          ),
                          const Spacer(),
                          if (_dueDate != null)
                            GestureDetector(
                              onTap: () => setState(() => _dueDate = null),
                              child: const Icon(Icons.close_rounded,
                                  size: 18, color: AppColors.textSecondary),
                            ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // ── Save button ─────────────────────────────────────
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _save,
                      icon: Icon(_isEditing ? Icons.save_rounded : Icons.add_rounded),
                      label: Text(_isEditing ? 'Save Changes' : 'Create Todo'),
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
    );
  }
}
