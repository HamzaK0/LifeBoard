import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'controllers/board_controller.dart';
import 'theme/app_theme.dart';
import 'views/tasks_page.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => BoardController()..loadTasks(),
      child: const LifeBoardApp(),
    ),
  );
}

class LifeBoardApp extends StatelessWidget {
  const LifeBoardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'LifeBoard',
      theme: AppTheme.light(),
      home: const TasksPage(),
    );
  }
}
