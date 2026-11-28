import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../screens/MainContainer.dart';
import '../../screens/signup_screen.dart'; // Update this import to your correct screen

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  _LoginFormState createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;

  void _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showError('Please fill in both fields.');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Authenticate the user
      await _auth.signInWithEmailAndPassword(email: email, password: password);

      // Navigate to the MainContainer
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MainContainer()),
      );
    } catch (e) {
      _showError(e.toString());
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showError(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Login Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Email Field
        TextField(
          controller: _emailController,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            labelText: 'Email Address',
            prefixIcon: const Icon(Icons.mail, color: Colors.grey),
            labelStyle: const TextStyle(color: Colors.grey),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20), // Fully rounded
              borderSide: const BorderSide(color: Colors.grey),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20), // Fully rounded
              borderSide: const BorderSide(color: Colors.green),
            ),
          ),
        ),
        const SizedBox(height: 15), // Reduced spacing
        // Password Field
        TextField(
          controller: _passwordController,
          obscureText: true,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            labelText: 'Password',
            prefixIcon: const Icon(Icons.lock, color: Colors.grey),
            labelStyle: const TextStyle(color: Colors.grey),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20), // Fully rounded
              borderSide: const BorderSide(color: Colors.grey),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20), // Fully rounded
              borderSide: const BorderSide(color: Colors.green),
            ),
          ),
        ),
        const SizedBox(height: 20), // Reduced spacing
        // Login Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _login,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 179, 255, 0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20), // Fully rounded
              ),
              padding:
                  const EdgeInsets.symmetric(vertical: 12), // Reduced padding
            ),
            child: _isLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text(
                    'Start My Journey!',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 18, // Reduced font size
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 10),
        // Sign-Up Navigation
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Don’t have an account?',
              style: TextStyle(
                color: Colors.white,
                fontSize: 15, // Reduced font size
              ),
            ),
            TextButton(
              onPressed: () {
                // Navigate to Sign Up Screen
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SignUpScreen()),
                );
              },
              child: const Text(
                'SIGN UP',
                style: TextStyle(
                  color: Color.fromARGB(255, 179, 255, 0),
                  fontSize: 17, // Reduced font size
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
