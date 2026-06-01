import 'package:flutter/material.dart';
import 'services/app_state.dart';
import 'screens/login_screen.dart';
import 'screens/main_navigation_holder.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // Global application state containing repository accessors
  final AppState _appState = AppState();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Academica Gradebook',
      debugShowCheckedModeBanner: false,
      
      // Clean modern theme configuration
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4F46E5), // Indigo
          primary: const Color(0xFF4F46E5),
          secondary: const Color(0xFF10B981), // Emerald
          background: const Color(0xFFF8FAFC),
        ),
        
        // Input decoration theme for forms and dialog textfields
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: BorderSide(color: Colors.grey.shade200, width: 1.0),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: BorderSide(color: Colors.grey.shade200, width: 1.0),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: const BorderSide(color: Color(0xFF6366F1), width: 1.5),
          ),
          labelStyle: const TextStyle(fontSize: 14.0, color: Color(0xFF64748B)),
          hintStyle: const TextStyle(fontSize: 14.0, color: Color(0xFF94A3B8)),
        ),

        // Dialog theme configurations
        dialogTheme: DialogThemeData(
          backgroundColor: Colors.white,
          elevation: 8.0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24.0),
          ),
        ),

        // Divider theme configuration
        dividerTheme: DividerThemeData(
          color: Colors.grey.shade100,
          thickness: 1.0,
        ),
      ),

      // Route entry listener
      home: ListenableBuilder(
        listenable: _appState,
        builder: (context, _) {
          if (!_appState.isAuthenticated) {
            return LoginScreen(
              appState: _appState,
              onLoginSuccess: () {
                // Rebuilds routing into dashboard upon successful login
                setState(() {});
              },
            );
          }
          
          return MainNavigationHolder(
            appState: _appState,
            onLogout: () async {
              await _appState.logout();
              setState(() {});
            },
          );
        },
      ),
    );
  }
}
