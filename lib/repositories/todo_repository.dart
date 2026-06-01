import '../models/todo.dart';

abstract class TodoRepository {
  Future<List<Todo>> fetchTodos();
  Future<Todo> addTodo(Todo todo);
  Future<void> updateTodo(Todo todo);
  Future<void> deleteTodo(String id);
}
