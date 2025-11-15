// lib/screens/todo_list_screen.dart

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/todo.dart'; // Import model Todo

// Enum untuk status filter
enum FilterType { all, completed, pending }

class TodoListScreen extends StatefulWidget {
  @override
  _TodoListScreenState createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  List<Todo> _todos = [];
  List<Todo> _filteredTodos = [];
  FilterType _currentFilter = FilterType.all;

  @override
  void initState() {
    super.initState();
    _loadTodos(); // Muat data saat aplikasi pertama kali dibuka
  }

  // --- Operasi Penyimpanan (SharedPreferences) ---

  Future<void> _loadTodos() async {
    final prefs = await SharedPreferences.getInstance();
    String? todosString = prefs.getString('todos');

    if (todosString != null) {
      List<dynamic> todosJson = jsonDecode(todosString);
      setState(() {
        _todos = todosJson.map((json) => Todo.fromJson(json)).toList();
        _filterTodos(); // Terapkan filter setelah data dimuat
      });
    }
  }

  Future<void> _saveTodos() async {
    final prefs = await SharedPreferences.getInstance();
    List<Map<String, dynamic>> todosJson =
    _todos.map((todo) => todo.toJson()).toList();
    String todosString = jsonEncode(todosJson);
    await prefs.setString('todos', todosString);
  }

  // --- Operasi CRUD (Create, Read, Update, Delete) ---

  void _addTodo(String title) {
    if (title.trim().isEmpty) return; // Validasi input tidak boleh kosong
    setState(() {
      _todos.add(Todo(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        createdAt: DateTime.now(),
      ));
      _filterTodos();
    });
    _saveTodos();
  }

  void _updateTodo(int index, String newTitle) {
    if (newTitle.trim().isEmpty) return; // Validasi input
    setState(() {
      // Cari todo asli berdasarkan ID untuk memastikan kita mengedit item yang benar
      final originalTodo = _todos.firstWhere((t) => t.id == _filteredTodos[index].id);
      originalTodo.title = newTitle;
      _filterTodos();
    });
    _saveTodos();
  }

  void _toggleTodoStatus(int index) {
    setState(() {
      final originalTodo = _todos.firstWhere((t) => t.id == _filteredTodos[index].id);
      originalTodo.isDone = !originalTodo.isDone;
      _filterTodos();
    });
    _saveTodos();
  }

  void _deleteTodo(int index) {
    String deletedTitle = _filteredTodos[index].title;
    setState(() {
      _todos.removeWhere((t) => t.id == _filteredTodos[index].id);
      _filterTodos();
    });
    _saveTodos();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('"$deletedTitle" telah dihapus')),
    );
  }

  // --- Logika Filter ---

  void _filterTodos() {
    setState(() {
      switch (_currentFilter) {
        case FilterType.completed:
          _filteredTodos = _todos.where((todo) => todo.isDone).toList();
          break;
        case FilterType.pending:
          _filteredTodos = _todos.where((todo) => !todo.isDone).toList();
          break;
        case FilterType.all:
        default:
          _filteredTodos = List.from(_todos);
          break;
      }
    });
  }

  // --- Komponen UI (Dialogs) ---

  void _showTodoDialog({int? index}) {
    final isEdit = index != null;
    final titleController = TextEditingController(
      text: isEdit ? _filteredTodos[index].title : '',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEdit ? 'Edit Todo' : 'Tambah Todo'),
        content: TextField(
          controller: titleController,
          autofocus: true,
          decoration: InputDecoration(
            labelText: 'Judul',
            border: OutlineInputBorder(),
          ),
          onSubmitted: (value) {
            _handleDialogSubmit(isEdit, index, titleController.text);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              _handleDialogSubmit(isEdit, index, titleController.text);
            },
            child: Text(isEdit ? 'Update' : 'Simpan'),
          ),
        ],
      ),
    );
  }

  void _handleDialogSubmit(bool isEdit, int? index, String title) {
    if (isEdit) {
      _updateTodo(index!, title);
    } else {
      _addTodo(title);
    }
    Navigator.pop(context);
  }

  void _showDeleteDialog(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Hapus Todo'),
        content: Text('Yakin ingin menghapus "${_filteredTodos[index].title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteTodo(index);
            },
            child: Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Todo List'),
        actions: [
          PopupMenuButton<FilterType>(
            onSelected: (FilterType result) {
              setState(() {
                _currentFilter = result;
                _filterTodos();
              });
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<FilterType>>[
              const PopupMenuItem<FilterType>(
                value: FilterType.all,
                child: Text('Semua'),
              ),
              const PopupMenuItem<FilterType>(
                value: FilterType.pending,
                child: Text('Belum Selesai'),
              ),
              const PopupMenuItem<FilterType>(
                value: FilterType.completed,
                child: Text('Selesai'),
              ),
            ],
            icon: const Icon(Icons.filter_list),
          ),
        ],
      ),
      body: _filteredTodos.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_box_outline_blank, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              _todos.isEmpty ? 'Belum ada todo' : 'Tidak ada todo di filter ini',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
          ],
        ),
      )
          : ListView.builder(
        itemCount: _filteredTodos.length,
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        itemBuilder: (context, index) {
          final todo = _filteredTodos[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            // #### PERBAIKAN DI SINI ####
            // CheckboxListTile dibungkus dengan GestureDetector untuk menangani onLongPress
            child: GestureDetector(
              onLongPress: () => _showDeleteDialog(index), // event dipindahkan ke sini
              child: CheckboxListTile(
                controlAffinity: ListTileControlAffinity.leading,
                value: todo.isDone,
                onChanged: (bool? value) {
                  _toggleTodoStatus(index);
                },
                title: Text(
                  todo.title,
                  style: TextStyle(
                    decoration: todo.isDone ? TextDecoration.lineThrough : null,
                    color: todo.isDone ? Colors.grey : null,
                  ),
                ),
                secondary: IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blueGrey),
                  onPressed: () => _showTodoDialog(index: index),
                ),
              ),
            ),
            // #############################
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showTodoDialog(),
        tooltip: 'Tambah Todo',
        child: const Icon(Icons.add),
      ),
    );
  }
}
