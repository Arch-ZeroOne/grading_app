// import 'dart:convert';
// import 'package:http/http.dart' as http;
import '../models/user.dart';
import 'auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  // --- FIREBASE AUTH CONFIGURATION ---
  // Leave these blank as requested. Once you have a Firebase project:
  // 1. Set your Firebase Web API Key in apiKey.
  // 2. The repo will automatically start using Firebase REST Auth API instead of the local simulation.
  static const String firebaseApiKey = ''; 
  static const String firebaseAuthUrl = 'https://identitytoolkit.googleapis.com/v1/accounts';

  // Local simulated database for authentication fallback
  static final Map<String, String> _simulatedUsers = {
    'teacher': 'password',   // Legacy default
    'username': 'password',  // Static demo account
  };
  
  User? _currentUser;

  bool get isFirebaseConfigured => false; // Set to false to disable network authentication for static viewing

  @override
  Future<User?> login(String username, String password) async {
    // Artificial latency for visual progress loading indicators
    await Future.delayed(const Duration(milliseconds: 800));

    /* Firebase code commented out for static showcase mode
    if (isFirebaseConfigured) {
      try {
        final url = Uri.parse('$firebaseAuthUrl:signInWithPassword?key=$firebaseApiKey');
        final response = await http.post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'email': '$username@gradingapp.local', // Firebase uses email, we map username to a local domain
            'password': password,
            'returnSecureToken': true,
          }),
        );

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          _currentUser = User(
            id: data['localId'] as String,
            username: username,
            createdAt: DateTime.now(),
          );
          return _currentUser;
        } else {
          final errorData = jsonDecode(response.body);
          final message = errorData['error']?['message'] ?? 'Authentication failed';
          throw Exception(message);
        }
      } catch (e) {
        throw Exception('Firebase login error: $e');
      }
    } else {
    */
      // Local simulated login
      if (_simulatedUsers.containsKey(username) && _simulatedUsers[username] == password) {
        _currentUser = User(
          id: 'local_uid_${username.hashCode}',
          username: username,
          createdAt: DateTime.now(),
        );
        return _currentUser;
      } else {
        throw Exception('Invalid username or password (Static Showcase Mode)');
      }
    // }
  }

  @override
  Future<User?> register(String username, String password) async {
    await Future.delayed(const Duration(milliseconds: 800));

    if (username.trim().isEmpty || password.length < 6) {
      throw Exception('Username cannot be empty, password must be at least 6 characters.');
    }

    /* Firebase code commented out for static showcase mode
    if (isFirebaseConfigured) {
      try {
        final url = Uri.parse('$firebaseAuthUrl:signUp?key=$firebaseApiKey');
        final response = await http.post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'email': '$username@gradingapp.local',
            'password': password,
            'returnSecureToken': true,
          }),
        );

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          _currentUser = User(
            id: data['localId'] as String,
            username: username,
            createdAt: DateTime.now(),
          );
          return _currentUser;
        } else {
          final errorData = jsonDecode(response.body);
          final message = errorData['error']?['message'] ?? 'Registration failed';
          throw Exception(message);
        }
      } catch (e) {
        throw Exception('Firebase register error: $e');
      }
    } else {
    */
      // Local simulated registration
      if (_simulatedUsers.containsKey(username)) {
        throw Exception('Username "$username" is already registered.');
      }
      _simulatedUsers[username] = password;
      _currentUser = User(
        id: 'local_uid_${username.hashCode}',
        username: username,
        createdAt: DateTime.now(),
      );
      return _currentUser;
    // }
  }

  @override
  Future<void> logout() async {
    _currentUser = null;
  }

  @override
  Future<User?> getCurrentUser() async {
    return _currentUser;
  }
}
