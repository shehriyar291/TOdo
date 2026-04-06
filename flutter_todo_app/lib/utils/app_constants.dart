class AppConstants {
  AppConstants._();

  static const String baseUrl = 'http://10.0.2.2:3000/api';
  static const String localUrl = 'http://localhost:3000/api';

  static const List<String> categories = [
    'Work',
    'Personal',
    'Shopping',
    'Health',
    'Education',
    'Other',
  ];

  static const List<String> priorities = ['Low', 'Medium', 'High'];

  static const String appName = 'TodoApp';
}
