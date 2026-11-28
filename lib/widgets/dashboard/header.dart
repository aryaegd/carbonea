import 'package:cloud_firestore/cloud_firestore.dart'; // Pastikan Firestore terpasang
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/widgets/dashboard/rewards.dart';
import 'package:flutter_application_1/widgets/other/profile.dart';

class HeaderSection extends StatefulWidget {
  const HeaderSection({super.key});

  @override
  _HeaderSectionState createState() => _HeaderSectionState();
}

class _HeaderSectionState extends State<HeaderSection> {
  String _userName = '...'; // Default value sebelum data dimuat

  @override
  void initState() {
    super.initState();
    _fetchUserName();
  }

  Future<void> _fetchUserName() async {
    try {
      // Ambil UID dari user yang sedang login
      final user = FirebaseAuth.instance.currentUser;

      if (user != null) {
        final uid = user.uid;

        // Ambil data pengguna dari koleksi Firestore
        final snapshot =
            await FirebaseFirestore.instance.collection('users').doc(uid).get();

        if (snapshot.exists) {
          setState(() {
            String fetchedName = snapshot.data()?['name'] ?? 'User';

            // Potong nama jika panjangnya lebih dari 12 karakter
            _userName = fetchedName.length > 15
                ? '${fetchedName.substring(0, 15)}' // Tambahkan elipsis
                : fetchedName;
          });
        }
      }
    } catch (e) {
      // Tangani error jika gagal memuat data
      setState(() {
        _userName = 'User'; // Default jika terjadi error
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        RichText(
          text: TextSpan(
            text: 'Hello, ',
            style: const TextStyle(
              color: Colors.white,
              fontFamily: 'Poppins',
              fontSize: 24,
            ),
            children: [
              TextSpan(
                text: _userName,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        Row(
          children: [
            // Tombol Box Hadiah
            GestureDetector(
              onTap: () {
                // Navigasi ke layar RewardsScreen
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const RewardsScreen(),
                  ),
                );
              },
              child: const Icon(
                Icons.card_giftcard,
                color: Colors.white,
                size: 30,
              ),
            ),
            const SizedBox(width: 20), // Jarak antara ikon hadiah dan profil
            // Tombol Profil
            GestureDetector(
              onTap: () {
                // Navigasi ke layar ProfileSettingsScreen
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ProfileSettingsScreen(),
                  ),
                );
              },
              child: const Icon(
                Icons.account_circle,
                color: Colors.white,
                size: 30,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
