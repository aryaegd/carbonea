import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class Co2PreventionSection extends StatefulWidget {
  const Co2PreventionSection({super.key});

  @override
  _Co2PreventionSectionState createState() => _Co2PreventionSectionState();
}

class _Co2PreventionSectionState extends State<Co2PreventionSection> {
  String _totalCo2Text = '...'; // Default loading value

  @override
  void initState() {
    super.initState();
    _fetchCarbonData();
  }

  Future<void> _fetchCarbonData() async {
    try {
      // Ambil UID dari pengguna yang sedang login
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final uid = user.uid;

        // Ambil data dari Firestore
        final snapshot =
            await FirebaseFirestore.instance.collection('users').doc(uid).get();

        if (snapshot.exists) {
          final totalCarbonPrevented =
              snapshot.data()?['total_carbon_prevented'] ?? 0;

          // Format angka untuk tampilan
          setState(() {
            _totalCo2Text = _formatNumber(totalCarbonPrevented.toDouble());
          });
        } else {
          // Jika data tidak ditemukan
          setState(() {
            _totalCo2Text = '0';
          });
        }
      }
    } catch (e) {
      // Error handling
      setState(() {
        _totalCo2Text = '0';
      });
    }
  }

  // Fungsi untuk memformat angka
  String _formatNumber(double number) {
    if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}k'; // Contoh: 1500 -> 1.5k
    }
    return number.toStringAsFixed(0); // Contoh: 500 -> 500
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 179, 255, 0),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color.fromARGB(255, 194, 194, 194).withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: const TextSpan(
                    children: [
                      TextSpan(
                        text: 'Congrats',
                        style: TextStyle(
                          color: Color.fromARGB(255, 0, 0, 0),
                          fontFamily: 'Poppins',
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextSpan(
                        text: ', you’ve prevent',
                        style: TextStyle(
                          color: Color.fromARGB(255, 0, 0, 0),
                          fontFamily: 'Poppins',
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  _totalCo2Text, // Data dari Firestore
                  style: const TextStyle(
                    color: Color.fromARGB(255, 0, 0, 0),
                    fontFamily: 'Inter',
                    fontSize: 85,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -4,
                    height: 0.9,
                  ),
                ),
                const SizedBox(height: 0),
                RichText(
                  text: const TextSpan(
                    children: [
                      TextSpan(
                        text: 'gram of CO₂ ',
                        style: TextStyle(
                          color: Color.fromARGB(255, 0, 0, 0),
                          fontFamily: 'Poppins',
                          fontSize: 11,
                        ),
                      ),
                      TextSpan(
                        text: 'from polluting the air',
                        style: TextStyle(
                          color: Color.fromARGB(255, 0, 0, 0),
                          fontFamily: 'Poppins',
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Image.asset(
            'assets/images/Asset 2@4x.png',
            height: 130,
          ),
        ],
      ),
    );
  }
}
