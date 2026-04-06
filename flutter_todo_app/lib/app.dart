import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'utils/app_theme.dart';
import 'viewmodels/theme_viewmodel.dart';
import 'routes/app_routes.dart';
import 'views/screens/home_screen.dart';
import 'views/screens/add_edit_todo_screen.dart';
import 'views/screens/todo_detail_screen.dart';
import 'views/screens/category_screen.dart';
import 'views/screens/search_screen.dart';
import 'views/screens/settings_screen.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeViewModel>(
      builder: (context, themeVm, _) {
        return MaterialApp(
          title: 'TodoApp',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeVm.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          initialRoute: AppRoutes.home,
          routes: {
            AppRoutes.home: (_) => const HomeScreen(),
            AppRoutes.addTodo: (_) => const AddEditTodoScreen(),
            AppRoutes.editTodo: (_) => const AddEditTodoScreen(),
            AppRoutes.todoDetail: (_) => const TodoDetailScreen(),
            AppRoutes.categories: (_) => const CategoryScreen(),
            AppRoutes.search: (_) => const SearchScreen(),
            AppRoutes.settings: (_) => const SettingsScreen(),
          },
        );
      },
    );
  }
}
