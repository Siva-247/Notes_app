import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LoginPage extends StatefulWidget {
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // Access the global Supabase client instance
  final SupabaseClient supabase = Supabase.instance.client;
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool loading = false;
  String errorMessage = "";

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> signIn() async {
    setState(() {
      loading = true;
      errorMessage = "";
    });

    try {
      await supabase.auth.signInWithPassword(
        email: emailController.text,
        password: passwordController.text,
      );
    } on AuthException catch (e) {
      setState(() {
        errorMessage = "Login failed: ${e.message}";
      });
    } catch (e) {
      setState(() {
        errorMessage = "Unexpected error: $e";
      });
    }

    setState(() {
      loading = false;
    });
  }

  Future<void> signUp() async {
    setState(() {
      loading = true;
      errorMessage = "";
    });

    try {
      await supabase.auth.signUp(
        email: emailController.text,
        password: passwordController.text,
      );
    } on AuthException catch (e) {
      setState(() {
        errorMessage = "Sign up failed: ${e.message}";
      });
    } catch (e) {
      setState(() {
        errorMessage = "Unexpected error: $e";
      });
    }

    setState(() {
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Set the background color to a light yellow
      backgroundColor: Colors.yellow.shade100,

      appBar: AppBar(
        title: const Text("Login / Sign Up"),
        // Make AppBar transparent to blend with the yellow background
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.stretch, // Stretch buttons across the width
          children: [
            // ⭐ MODIFICATION: Replaced Icon with Image.asset
            Image.asset(
              'lib/assets/lock_image.png', // Assumes asset is declared in pubspec.yaml
              height: 120,
            ),
            // const Icon(Icons.lock_open, size: 100, color: Colors.indigo), // Old line

            const SizedBox(height: 30),
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: "Email",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: "Password",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            if (errorMessage.isNotEmpty)
              Text(
                errorMessage,
                style: const TextStyle(
                    color: Colors.red, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            const SizedBox(height: 20),

            // Sign In Button
            ElevatedButton(
              onPressed: loading ? null : signIn,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
              ),
              child: loading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 3),
                    )
                  : const Text("Sign In", style: TextStyle(fontSize: 16)),
            ),

            const SizedBox(height: 10),

            // Sign Up Button
            TextButton(
              onPressed: loading ? null : signUp,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                foregroundColor: Colors.indigo,
              ),
              child: loading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          color: Colors.indigo, strokeWidth: 3),
                    )
                  : const Text("Create Account",
                      style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}
