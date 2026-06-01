// import 'dart:convert';
// import 'package:http/http.dart' as http;
import '../models/todo.dart';
import 'todo_repository.dart';

class FirebaseTodoRepository implements TodoRepository {
  // --- FIREBASE REALTIME DATABASE CONFIGURATION ---
  // Leave this blank. When configured, it should be the URL of your Realtime Database:
  // e.g. 'https://your-project-id-default-rtdb.firebaseio.com'
  static const String databaseUrl = '';

  // Local simulated database fallback
  final List<Todo> _localTodos = [
    Todo(
      id: 'todo_1',
      title: 'Grade Calculus II Midterms',
      isCompleted: false,
      dueDate: DateTime.now().add(const Duration(days: 2)),
      priority: 'High',
    ),
    Todo(
      id: 'todo_2',
      title: 'Email grading policy updates to Intro to CS class',
      isCompleted: true,
      dueDate: DateTime.now().subtract(const Duration(days: 1)),
      priority: 'Medium',
    ),
    Todo(
      id: 'todo_3',
      title: 'Prepare final project guidelines for Creative Writing',
      isCompleted: false,
      dueDate: DateTime.now().add(const Duration(days: 5)),
      priority: 'Low',
    ),
  ];

  bool get isFirebaseConfigured => false; // Set to false to disable database HTTP queries for static viewing

  @override
  Future<List<Todo>> fetchTodos() async {
    await Future.delayed(const Duration(milliseconds: 500));

    /* Firebase code commented out for static showcase mode
    if (isFirebaseConfigured) {
      try {
        final url = Uri.parse('$databaseUrl/todos.json');
        final response = await http.get(url);

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          if (data == null) return [];

          final List<Todo> todos = [];
          data.forEach((key, value) {
            if (value is Map) {
              final Map<String, dynamic> todoMap = Map<String, dynamic>.from(value);
              todoMap['id'] = key;
              todos.add(Todo.fromJson(todoMap));
            }
          });
          return todos;
        } else {
          throw Exception('Failed to fetch from Firebase: ${response.reasonPhrase}');
        }
      } catch (e) {
        throw Exception('Firebase fetch error: $e');
      }
    } else {
    */
      // Return local copy
      return List.of(_localTodos);
    // }
  }

  @override
  Future<Todo> addTodo(Todo todo) async {
    await Future.delayed(const Duration(milliseconds: 300));

    /* Firebase code commented out for static showcase mode
    if (isFirebaseConfigured) {
      try {
        final url = Uri.parse('$databaseUrl/todos.json');
        final response = await http.post(
          url,
          body: jsonEncode(todo.toJson()),
        );

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final String serverId = data['name'] as String;
          return todo.copyWith(id: serverId);
        } else {
          throw Exception('Failed to add to Firebase: ${response.reasonPhrase}');
        }
      } catch (e) {
        throw Exception('Firebase add error: $e');
      }
    } else {
    */
      final newTodo = todo.copyWith(
        id: 'local_todo_${DateTime.now().millisecondsSinceEpoch}',
      );
      _localTodos.add(newTodo);
      return newTodo;
    // }
  }

  @override
  Future<void> updateTodo(Todo todo) async {
    await Future.delayed(const Duration(milliseconds: 200));

    /* Firebase code commented out for static showcase mode
    if (isFirebaseConfigured) {
      try {
        final url = Uri.parse('$databaseUrl/todos/${todo.id}.json');
        final response = await http.put(
          url,
          body: jsonEncode(todo.toJson()),
        );

        if (response.statusCode != 200) {
          throw Exception('Failed to update in Firebase: ${response.reasonPhrase}');
        }
      } catch (e) {
        throw Exception('Firebase update error: $e');
      }
    } else {
    */
      final index = _localTodos.indexWhere((element) => element.id == todo.id);
      if (index != -1) {
        _localTodos[index] = todo;
      } else {
        throw Exception('Todo task not found in local memory');
      }
    // }
  }

  @override
  Future<void> deleteTodo(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));

    /* Firebase code commented out for static showcase mode
    if (isFirebaseConfigured) {
      try {
        final url = Uri.parse('$databaseUrl/todos/$id.json');
        final response = await http.delete(url);

        if (response.statusCode != 200) {
          throw Exception('Failed to delete from Firebase: ${response.reasonPhrase}');
        }
      } catch (e) {
        throw Exception('Firebase delete error: $e');
      }
    } else {
    */
      _localTodos.removeWhere((element) => element.id == id);
    // }
  }
}
