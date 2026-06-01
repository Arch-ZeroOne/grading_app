import 'package:flutter/material.dart';
import '../models/course.dart';
import '../models/student.dart';
import '../models/assessment.dart';
import '../models/grade.dart';
import '../models/todo.dart';
import '../models/user.dart';
import '../repositories/auth_repository.dart';
import '../repositories/firebase_auth_repository.dart';
import '../repositories/todo_repository.dart';
import '../repositories/firebase_todo_repository.dart';
import '../repositories/grading_repository.dart';
import '../repositories/mock_grading_repository.dart';

class AppState extends ChangeNotifier {
  // Inject repository implementations (OOP Interface references)
  final AuthRepository authRepository = FirebaseAuthRepository();
  final TodoRepository todoRepository = FirebaseTodoRepository();
  final GradingRepository gradingRepository = MockGradingRepository();

  User? _currentUser;
  Student? _currentStudent; // Tracks active student profile
  
  List<Course> _courses = [];
  List<Student> _students = [];
  List<Todo> _todos = [];
  
  // Cache for assessments and grades grouped by course ID
  final Map<String, List<Assessment>> _assessments = {};
  final Map<String, List<Grade>> _grades = {};

  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  User? get currentUser => _currentUser;
  Student? get currentStudent => _currentStudent;
  bool get isAuthenticated => _currentUser != null && _currentStudent != null;
  List<Course> get courses => _courses;
  List<Student> get students => _students;
  List<Todo> get todos => _todos;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<Assessment> getAssessmentsForCourse(String courseId) => _assessments[courseId] ?? [];
  List<Grade> getGradesForCourse(String courseId) => _grades[courseId] ?? [];

  // Helper check to show warning banner in UI if Firebase endpoints are empty
  bool get isFirebaseTodoConfigured => (todoRepository as FirebaseTodoRepository).isFirebaseConfigured;
  bool get isFirebaseAuthConfigured => (authRepository as FirebaseAuthRepository).isFirebaseConfigured;

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Refreshes and loads all data after authenticating
  Future<void> loadAllData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _courses = await gradingRepository.getCourses();
      _students = await gradingRepository.getStudents();
      _todos = await todoRepository.fetchTodos();

      // Fetch assessments and grades for each course
      for (var course in _courses) {
        _assessments[course.id] = await gradingRepository.getAssessments(course.id);
        _grades[course.id] = await gradingRepository.getGrades(course.id);
      }
    } catch (e) {
      _errorMessage = 'Error loading data: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- AUTH OPERATIONS ---

  Future<bool> login(String username, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await authRepository.login(username, password);
      if (user != null) {
        _currentUser = user;
        await loadAllData();

        // Match student profile
        // Search by username, rollNumber, or email
        final matchedStudent = _students.firstWhere(
          (s) => s.rollNumber.toLowerCase() == username.toLowerCase() ||
                 s.email.toLowerCase() == username.toLowerCase() ||
                 s.name.toLowerCase() == username.toLowerCase(),
          orElse: () {
            // Fallback: If it's 'teacher' or default, use Alice Vance (first seeded student)
            return _students.isNotEmpty ? _students.first : Student(id: 'temp', name: username, rollNumber: 'N/A', email: '$username@university.edu');
          }
        );
        _currentStudent = matchedStudent;
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> registerStudent({
    required String username,
    required String password,
    required String name,
    required String rollNumber,
    required String email,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await authRepository.register(username, password);
      if (user != null) {
        _currentUser = user;
        
        // Add student to the database
        final student = Student(
          id: '',
          name: name,
          rollNumber: rollNumber,
          email: email,
        );
        final savedStudent = await gradingRepository.addStudent(student);
        
        // Reload all data so we get other students & courses
        await loadAllData();
        
        // Explicitly set current student
        _currentStudent = _students.firstWhere(
          (s) => s.id == savedStudent.id,
          orElse: () => savedStudent,
        );
        
        // Seed default grades for this new student in CS 101, MATH 201, ENG 102 so they see sample data!
        await _seedDefaultGradesForNewStudent(savedStudent.id);
        
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _seedDefaultGradesForNewStudent(String studentId) async {
    final List<Grade> gradesToSeed = [];
    
    // CS 101 Assessments
    final csAssessments = _assessments['c_cs101'] ?? [];
    if (csAssessments.isNotEmpty) {
      gradesToSeed.addAll([
        Grade(id: '', studentId: studentId, assessmentId: 'a_cs_hw1', scoreObtained: 88.0),
        Grade(id: '', studentId: studentId, assessmentId: 'a_cs_hw2', scoreObtained: 92.0),
        Grade(id: '', studentId: studentId, assessmentId: 'a_cs_q1', scoreObtained: 44.0),
        Grade(id: '', studentId: studentId, assessmentId: 'a_cs_mid', scoreObtained: 81.0),
        Grade(id: '', studentId: studentId, assessmentId: 'a_cs_fin', scoreObtained: 85.0),
      ]);
    }
    
    // MATH 201 Assessments
    final mathAssessments = _assessments['c_math201'] ?? [];
    if (mathAssessments.isNotEmpty) {
      gradesToSeed.addAll([
        Grade(id: '', studentId: studentId, assessmentId: 'a_ma_hw1', scoreObtained: 78.0),
        Grade(id: '', studentId: studentId, assessmentId: 'a_ma_hw2', scoreObtained: 80.0),
        Grade(id: '', studentId: studentId, assessmentId: 'a_ma_mid', scoreObtained: 74.0),
        Grade(id: '', studentId: studentId, assessmentId: 'a_ma_fin', scoreObtained: 90.0),
      ]);
    }

    // ENG 102 Assessments
    final engAssessments = _assessments['c_eng102'] ?? [];
    if (engAssessments.isNotEmpty) {
      gradesToSeed.addAll([
        Grade(id: '', studentId: studentId, assessmentId: 'a_eg_p1', scoreObtained: 46.0),
        Grade(id: '', studentId: studentId, assessmentId: 'a_eg_p2', scoreObtained: 45.0),
        Grade(id: '', studentId: studentId, assessmentId: 'a_eg_mid', scoreObtained: 88.0),
        Grade(id: '', studentId: studentId, assessmentId: 'a_eg_fin', scoreObtained: 91.0),
      ]);
    }

    if (gradesToSeed.isNotEmpty) {
      await gradingRepository.saveGrades(gradesToSeed);
      // Reload caches
      _grades['c_cs101'] = await gradingRepository.getGrades('c_cs101');
      _grades['c_math201'] = await gradingRepository.getGrades('c_math201');
      _grades['c_eng102'] = await gradingRepository.getGrades('c_eng102');
    }
  }

  Future<void> logout() async {
    await authRepository.logout();
    _currentUser = null;
    _currentStudent = null;
    _courses.clear();
    _students.clear();
    _todos.clear();
    _assessments.clear();
    _grades.clear();
    notifyListeners();
  }

  // --- STUDENT PLANNING OPERATIONS ---

  Future<void> loadTodos() async {
    try {
      _todos = await todoRepository.fetchTodos();
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to fetch todos: $e';
      notifyListeners();
    }
  }

  Future<void> addTodo(String title, String priority, DateTime dueDate, {String? courseId}) async {
    try {
      final todo = Todo(
        id: '',
        title: title,
        priority: priority,
        dueDate: dueDate,
        courseId: courseId,
      );
      final savedTodo = await todoRepository.addTodo(todo);
      _todos.add(savedTodo);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to add todo: $e';
      notifyListeners();
    }
  }

  Future<void> toggleTodo(Todo todo) async {
    final updatedTodo = todo.copyWith(isCompleted: !todo.isCompleted);
    
    // Optimistic UI updates
    final index = _todos.indexWhere((element) => element.id == todo.id);
    if (index != -1) {
      _todos[index] = updatedTodo;
      notifyListeners();
    }

    try {
      await todoRepository.updateTodo(updatedTodo);
    } catch (e) {
      // Revert if failed
      if (index != -1) {
        _todos[index] = todo;
        _errorMessage = 'Failed to sync update with server: $e';
        notifyListeners();
      }
    }
  }

  Future<void> deleteTodo(String id) async {
    final index = _todos.indexWhere((element) => element.id == id);
    if (index == -1) return;
    
    final removedTodo = _todos[index];
    
    // Optimistic UI updates
    _todos.removeAt(index);
    notifyListeners();

    try {
      await todoRepository.deleteTodo(id);
    } catch (e) {
      // Revert if failed
      _todos.insert(index, removedTodo);
      _errorMessage = 'Failed to delete on server: $e';
      notifyListeners();
    }
  }
}
