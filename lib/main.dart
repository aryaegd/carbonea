import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_application_1/screens/login_screen.dart';
import 'firebase_options.dart';
import 'screens/new_activity_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();  // Pastikan inisialisasi widget selesai
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );  // Inisialisasi Firebase
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'carbonéa',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const LoginScreen(), // Halaman utama
    );
  }
}

/*
Anggota Kelompok:
Arya 
Elang
Dzaky
Wikan
*/