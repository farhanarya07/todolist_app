// lib/models/todo.dart

class Todo {
  String id;
  String title;
  bool isDone;
  DateTime createdAt;

  Todo({
    required this.id,
    required this.title,
    this.isDone = false, // Secara default, setiap todo baru belum selesai
    required this.createdAt,
  });

  /// Mengubah data Map (JSON) dari SharedPreferences menjadi objek Todo.
  factory Todo.fromJson(Map<String, dynamic> json) {
    return Todo(
      id: json['id'],
      title: json['title'],
      isDone: json['isDone'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  /// Mengubah objek Todo menjadi Map (JSON) agar bisa disimpan di SharedPreferences.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'isDone': isDone,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
