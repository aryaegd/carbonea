import 'package:flutter/material.dart';

class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 0),
        Image.asset(
          'assets/images/earth.png', // Pastikan path gambar benar
          height: 150,
        ),
        // Title
        const Text(
          'carbonéa.',
          style: TextStyle(
            fontSize: 60,
            fontWeight: FontWeight.bold,
            fontFamily: 'Inter',
            color: Color.fromARGB(255, 179, 255, 0), // Hijau terang
            letterSpacing: -1.5,
          ),
        ),
        // Subtitle
        RichText(
          textAlign: TextAlign.center,
          text: const TextSpan(
            children: [
              TextSpan(
                text: 'Every step ',
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'Inter',
                  color: Colors.white,
                ),
              ),
              TextSpan(
                text: 'you take brings us\n',
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'Inter',
                  color: Colors.white,
                ),
              ),
              TextSpan(
                text: 'closer to a ',
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'Inter',
                  color: Colors.white,
                ),
              ),
              TextSpan(
                text: 'cleaner earth.',
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
        // Illustration Image
      ],
    );
  }
}
