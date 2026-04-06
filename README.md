# 📝 TodoApp — Flutter + Node.js Full-Stack

A beautiful, full-stack Todo application with a **Flutter frontend** (Provider + MVVM) and a **Node.js Express backend**.

---

## 📸 Screenshots

> _Run the app to see the beautiful Material 3 UI with dark/light mode support._

---

## 🛠️ Tech Stack

| Layer | Technology |
|-------|-----------|
| **Frontend** | Flutter 3.x + Provider |
| **Architecture** | MVVM (Model-View-ViewModel) |
| **State Management** | Provider (`ChangeNotifier`) |
| **Backend** | Node.js + Express.js |
| **API** | RESTful JSON API |
| **Storage** | In-memory (array) |
| **HTTP Client** | `dart:http` package |
| **UI** | Material 3, Google Fonts (Poppins) |

---

## 📋 Prerequisites

- **Flutter SDK** 3.x — [Install Flutter](https://docs.flutter.dev/get-started/install)
- **Node.js** 18+ — [Install Node.js](https://nodejs.org)
- **npm** 9+ (comes with Node.js)
- An Android emulator, iOS simulator, or physical device

---

## 🚀 Setup Instructions

### 1. Clone the Repository

```bash
git clone https://github.com/shehriyar291/TOdo.git
cd TOdo
```

### 2. Start the Backend

```bash
cd backend
npm install
npm start
```

The backend will start at `http://localhost:3000`. You should see:
```
Todo backend server running on http://localhost:3000
```

### 3. Run the Flutter App

```bash
cd flutter_todo_app
flutter pub get
flutter run
```

> **Note:** When running on an Android emulator, the app uses `http://10.0.2.2:3000/api` to reach the host machine's localhost. For iOS simulator or web, it uses `http://localhost:3000/api`. You can also change the server URL from the **Settings** screen.

---

## 📡 API Documentation

Base URL: `http://localhost:3000/api`

### Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| `GET` | `/todos` | Get all todos (supports `?category=`, `?status=`, `?search=`) |
| `GET` | `/todos/:id` | Get a single todo by ID |
| `POST` | `/todos` | Create a new todo |
| `PUT` | `/todos/:id` | Update an existing todo |
| `DELETE` | `/todos/:id` | Delete a todo |
| `GET` | `/categories` | Get all category names |
| `GET` | `/stats` | Get statistics (total, completed, pending, by category) |

### Todo Model

```json
{
  "id": "uuid",
  "title": "string (required)",
  "description": "string",
  "category": "Work | Personal | Shopping | Health | Education | Other",
  "priority": "Low | Medium | High",
  "isCompleted": false,
  "dueDate": "2024-12-31T00:00:00.000Z",
  "createdAt": "2024-01-01T00:00:00.000Z",
  "updatedAt": "2024-01-01T00:00:00.000Z"
}
```

### Query Parameters for `GET /todos`

| Parameter | Values | Example |
|-----------|--------|---------|
| `category` | Work, Personal, Shopping, Health, Education, Other | `?category=Work` |
| `status` | `completed`, `pending` | `?status=pending` |
| `search` | any string | `?search=report` |

### Example Requests

```bash
# Get all todos
curl http://localhost:3000/api/todos

# Get pending work todos
curl "http://localhost:3000/api/todos?category=Work&status=pending"

# Search todos
curl "http://localhost:3000/api/todos?search=grocery"

# Create a todo
curl -X POST http://localhost:3000/api/todos \
  -H "Content-Type: application/json" \
  -d '{"title":"Buy milk","category":"Shopping","priority":"Low"}'

# Toggle complete
curl -X PUT http://localhost:3000/api/todos/<id> \
  -H "Content-Type: application/json" \
  -d '{"isCompleted": true}'

# Delete a todo
curl -X DELETE http://localhost:3000/api/todos/<id>

# Get stats
curl http://localhost:3000/api/stats
```

---

## 📁 Folder Structure

```
TOdo/
├── backend/                        # Node.js Express backend
│   ├── controllers/
│   │   └── todoController.js       # Request handlers (CRUD + stats)
│   ├── middleware/
│   │   └── errorHandler.js         # Centralized error handling
│   ├── models/
│   │   └── todoModel.js            # In-memory data store with seed data
│   ├── routes/
│   │   └── todoRoutes.js           # Express route definitions
│   ├── package.json
│   └── server.js                   # Entry point, CORS, middleware setup
│
├── flutter_todo_app/               # Flutter frontend
│   ├── lib/
│   │   ├── main.dart               # MultiProvider setup, app entry point
│   │   ├── app.dart                # MaterialApp with routes and theme
│   │   ├── models/
│   │   │   ├── todo_model.dart     # Todo data class (fromJson/toJson/copyWith)
│   │   │   └── category_model.dart # Category with icon and color
│   │   ├── services/
│   │   │   ├── api_service.dart    # HTTP client wrapper
│   │   │   └── todo_service.dart   # Todo API calls
│   │   ├── viewmodels/
│   │   │   ├── todo_viewmodel.dart     # Main todo list state
│   │   │   ├── add_todo_viewmodel.dart # Add/edit form state
│   │   │   └── theme_viewmodel.dart    # Theme + server URL state
│   │   ├── views/
│   │   │   ├── screens/
│   │   │   │   ├── home_screen.dart          # Dashboard with stats & list
│   │   │   │   ├── add_edit_todo_screen.dart  # Create/update a todo
│   │   │   │   ├── todo_detail_screen.dart    # Full todo detail view
│   │   │   │   ├── category_screen.dart       # Filter by category
│   │   │   │   ├── search_screen.dart         # Real-time search
│   │   │   │   └── settings_screen.dart       # Theme & server config
│   │   │   └── widgets/
│   │   │       ├── todo_card.dart        # Swipeable todo list item
│   │   │       ├── stats_card.dart       # Stat summary card
│   │   │       ├── category_chip.dart    # Category filter chip
│   │   │       ├── priority_badge.dart   # Colored priority indicator
│   │   │       ├── empty_state.dart      # Empty state widget
│   │   │       ├── custom_app_bar.dart   # Reusable app bar
│   │   │       └── loading_widget.dart   # Centered loading spinner
│   │   ├── utils/
│   │   │   ├── app_theme.dart        # Light & dark ThemeData
│   │   │   ├── app_colors.dart       # Color constants
│   │   │   ├── app_constants.dart    # API URLs, categories, priorities
│   │   │   └── helpers.dart          # Date formatting utilities
│   │   └── routes/
│   │       └── app_routes.dart       # Named route constants
│   └── pubspec.yaml
│
└── README.md
```

---

## 🏛️ Architecture

### MVVM Pattern

```
View (Screens & Widgets)
    ↕ Consumer<ViewModel> / Provider.of<ViewModel>
ViewModel (ChangeNotifier)
    ↕ Service calls
Service Layer (ApiService / TodoService)
    ↕ HTTP requests
Backend REST API
    ↕
In-Memory Data Store
```

- **Model**: Pure data classes (`Todo`, `CategoryModel`) with JSON serialization
- **View**: Flutter widgets that observe ViewModels via `Consumer<T>` or `context.watch<T>()`
- **ViewModel**: `ChangeNotifier` classes that hold state, call services, and call `notifyListeners()`
- **Service**: Stateless API helpers that perform HTTP requests and return parsed models

### State Management Flow

```
User Action → ViewModel method
  → Service HTTP call
  → Update ViewModel state
  → notifyListeners()
  → View rebuilds via Consumer
```

---

## ✨ Features

- ✅ Full CRUD for todos
- 🔍 Real-time search
- 🏷️ Category-based filtering (Work, Personal, Shopping, Health, Education, Other)
- ⚡ Priority levels (Low, Medium, High) with color coding
- 📅 Due date picker
- 📊 Dashboard stats (total, completed, pending)
- 🌗 Dark / Light mode toggle
- 📱 Responsive design (mobile, tablet, desktop)
- ↔️ Swipe-to-delete / swipe-to-edit with `flutter_slidable`
- 🔄 Pull-to-refresh
- ⚙️ Configurable server URL from Settings screen
- 🔔 Snackbar notifications for all actions
- 🚦 Loading, error, and empty states throughout

---

## 📦 Flutter Dependencies

| Package | Purpose |
|---------|---------|
| `provider` | State management |
| `http` | HTTP API calls |
| `intl` | Date formatting |
| `google_fonts` | Poppins font |
| `flutter_slidable` | Swipe actions on todo cards |
| `cupertino_icons` | iOS-style icons |