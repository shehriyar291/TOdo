const { v4: uuidv4 } = require('uuid');

const CATEGORIES = ['Work', 'Personal', 'Shopping', 'Health', 'Education', 'Other'];

let todos = [
  {
    id: uuidv4(),
    title: 'Prepare quarterly report',
    description: 'Compile Q3 metrics and present findings to the team.',
    category: 'Work',
    priority: 'High',
    isCompleted: false,
    dueDate: new Date(Date.now() + 3 * 24 * 60 * 60 * 1000).toISOString(),
    createdAt: new Date().toISOString(),
    updatedAt: new Date().toISOString(),
  },
  {
    id: uuidv4(),
    title: 'Buy groceries',
    description: 'Milk, eggs, bread, vegetables, and fruit.',
    category: 'Shopping',
    priority: 'Medium',
    isCompleted: false,
    dueDate: new Date(Date.now() + 1 * 24 * 60 * 60 * 1000).toISOString(),
    createdAt: new Date().toISOString(),
    updatedAt: new Date().toISOString(),
  },
  {
    id: uuidv4(),
    title: 'Morning jog',
    description: 'Run 5km in the park before breakfast.',
    category: 'Health',
    priority: 'Medium',
    isCompleted: true,
    dueDate: null,
    createdAt: new Date().toISOString(),
    updatedAt: new Date().toISOString(),
  },
  {
    id: uuidv4(),
    title: 'Finish Node.js course',
    description: 'Complete the remaining modules on Express and middleware.',
    category: 'Education',
    priority: 'High',
    isCompleted: false,
    dueDate: new Date(Date.now() + 7 * 24 * 60 * 60 * 1000).toISOString(),
    createdAt: new Date().toISOString(),
    updatedAt: new Date().toISOString(),
  },
  {
    id: uuidv4(),
    title: 'Call dentist',
    description: 'Schedule annual check-up appointment.',
    category: 'Personal',
    priority: 'Low',
    isCompleted: false,
    dueDate: null,
    createdAt: new Date().toISOString(),
    updatedAt: new Date().toISOString(),
  },
];

function getAll({ category, status, search } = {}) {
  let result = [...todos];

  if (category) {
    result = result.filter(
      (t) => t.category.toLowerCase() === category.toLowerCase()
    );
  }

  if (status === 'completed') {
    result = result.filter((t) => t.isCompleted === true);
  } else if (status === 'pending') {
    result = result.filter((t) => t.isCompleted === false);
  }

  if (search) {
    const term = search.toLowerCase();
    result = result.filter(
      (t) =>
        t.title.toLowerCase().includes(term) ||
        (t.description && t.description.toLowerCase().includes(term))
    );
  }

  return result;
}

function getById(id) {
  return todos.find((t) => t.id === id) || null;
}

function create({ title, description = '', category = 'Other', priority = 'Medium', isCompleted = false, dueDate = null }) {
  const now = new Date().toISOString();
  const todo = {
    id: uuidv4(),
    title,
    description,
    category,
    priority,
    isCompleted,
    dueDate: dueDate || null,
    createdAt: now,
    updatedAt: now,
  };
  todos.push(todo);
  return todo;
}

function update(id, fields) {
  const index = todos.findIndex((t) => t.id === id);
  if (index === -1) return null;

  const allowed = ['title', 'description', 'category', 'priority', 'isCompleted', 'dueDate'];
  const updates = {};
  for (const key of allowed) {
    if (Object.prototype.hasOwnProperty.call(fields, key)) {
      updates[key] = fields[key];
    }
  }

  todos[index] = { ...todos[index], ...updates, updatedAt: new Date().toISOString() };
  return todos[index];
}

function remove(id) {
  const index = todos.findIndex((t) => t.id === id);
  if (index === -1) return null;
  const [removed] = todos.splice(index, 1);
  return removed;
}

function getCategories() {
  return CATEGORIES;
}

function getStats() {
  const total = todos.length;
  const completed = todos.filter((t) => t.isCompleted).length;
  const pending = total - completed;

  const byCategory = {};
  for (const cat of CATEGORIES) {
    byCategory[cat] = todos.filter((t) => t.category === cat).length;
  }

  return { total, completed, pending, byCategory };
}

module.exports = { getAll, getById, create, update, remove, getCategories, getStats };
