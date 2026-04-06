const Todo = require('../models/todoModel');

function getAllTodos(req, res) {
  const { category, status, search } = req.query;
  const todos = Todo.getAll({ category, status, search });
  res.json(todos);
}

function getTodoById(req, res) {
  const todo = Todo.getById(req.params.id);
  if (!todo) {
    return res.status(404).json({ error: 'Todo not found' });
  }
  res.json(todo);
}

function createTodo(req, res) {
  const { title } = req.body;
  if (!title || typeof title !== 'string' || title.trim() === '') {
    return res.status(400).json({ error: 'Title is required' });
  }
  const todo = Todo.create({ ...req.body, title: title.trim() });
  res.status(201).json(todo);
}

function updateTodo(req, res) {
  const updated = Todo.update(req.params.id, req.body);
  if (!updated) {
    return res.status(404).json({ error: 'Todo not found' });
  }
  res.json(updated);
}

function deleteTodo(req, res) {
  const removed = Todo.remove(req.params.id);
  if (!removed) {
    return res.status(404).json({ error: 'Todo not found' });
  }
  res.json({ message: 'Todo deleted successfully', todo: removed });
}

function getCategories(req, res) {
  res.json(Todo.getCategories());
}

function getStats(req, res) {
  res.json(Todo.getStats());
}

module.exports = { getAllTodos, getTodoById, createTodo, updateTodo, deleteTodo, getCategories, getStats };
