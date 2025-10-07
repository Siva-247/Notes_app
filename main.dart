import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'pages/login_page.dart';
import 'pages/notes_page.dart';

// Access the global Supabase client instance
final supabase = Supabase.instance.client;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
      debug: true, // Shows debug logs
    );
  } catch (e) {
    runApp(ErrorScreen(message: "Failed to initialize Supabase: $e"));
    return;
  }

  runApp(const MyApp());
}

// --- Helper Widgets ---

class ErrorScreen extends StatelessWidget {
  final String message;
  const ErrorScreen({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Text(
            message,
            style: const TextStyle(color: Colors.red, fontSize: 18),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Supabase Notes App',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const AuthCheck(),
    );
  }
}

// --- Authentication Checker ---

class AuthCheck extends StatelessWidget {
  const AuthCheck({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: supabase.auth.onAuthStateChange,
      builder: (context, snapshot) {
        // 1. Loading State: Show a spinner while checking the session
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // 2. Error State
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(child: Text("Auth Error: ${snapshot.error}")),
          );
        }

        // 3. Authenticated State (FIXED: Uses currentSession)
        if (supabase.auth.currentSession != null) {
          return const NotesPage(); // Logged in
        }

        // 4. Unauthenticated State (FIXED: Removed const from constructor call)
        return LoginPage(); // Not logged in
      },
    );
  }
}
