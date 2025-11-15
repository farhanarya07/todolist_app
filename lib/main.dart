// lib/main.dart

import 'package:flutter/material.dart';
// Ganti 'todo_app_local' menjadi 'todolist_app' agar sesuai dengan nama proyek Anda
import 'package:todolist_app/screens/todo_list_screen.dart';

void main() {runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Todo List App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.deepPurple,
          foregroundColor: Colors.white,
          elevation: 2,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Colors.deepPurple,
          foregroundColor: Colors.white,
        ),
      ),
      home: TodoListScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
