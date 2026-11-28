import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class DistanceAchievedSection extends StatelessWidget {
  const DistanceAchievedSection({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _fetchJourneyData(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return const Text(
            'Error Fetching data',
            style: TextStyle(color: Colors.red),
          );
        }
        final data = snapshot.data ??
            {
              'walking': 0,
              'cycling': 0,
              'bus': 0,
            };

        return _buildDistanceAchievedSection(data);
      },
    );
  }

  Future<Map<String, dynamic>> _fetchJourneyData() async {
    try {
      // Dapatkan UID pengguna saat ini
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        print('No user is currently logged in.');
        return {'walking': 0, 'cycling': 0, 'bus': 0};
      }
      final uid = user.uid;
      print('Current User UID: $uid');

      // Definisikan rentang waktu (7 hari terakhir)
      final now = DateTime.now();
      final startOfWeek =
          now.subtract(const Duration(days: 7)); // 7 hari yang lalu
      final endOfWeek = now; // Hari ini

      print('Start of Week: $startOfWeek');
      print('End of Week: $endOfWeek');

      // Query Firestore untuk data perjalanan pengguna selama 7 hari terakhir
      final querySnapshot = await FirebaseFirestore.instance
          .collection('journey')
          .where('user_id', isEqualTo: uid)
          .where('date',
              isGreaterThanOrEqualTo: Timestamp.fromDate(startOfWeek))
          .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endOfWeek))
          .get();

      // Hitung jarak untuk setiap metode transportasi
      double walkingKm = 0;
      double cyclingKm = 0;
      double busKm = 0;

      for (var doc in querySnapshot.docs) {
        final data = doc.data();
        final movementMethod = data['movement_method'];
        final distanceKm = (data['distance_km'] ?? 0).toDouble();

        if (movementMethod == 'walking') {
          walkingKm += distanceKm;
        } else if (movementMethod == 'cycling') {
          cyclingKm += distanceKm;
        } else if (movementMethod == 'bus') {
          busKm += distanceKm;
        }
      }

      return {
        'walking': walkingKm,
        'cycling': cyclingKm,
        'bus': busKm,
      };
    } catch (e) {
      print('Error fetching data: $e');
      return {'walking': 0, 'cycling': 0, 'bus': 0};
    }
  }

  Widget _buildDistanceAchievedSection(Map<String, dynamic> data) {
    final walkingKm = data['walking'] ?? 0;
    final cyclingKm = data['cycling'] ?? 0;
    final busKm = data['bus'] ?? 0;

    // Total for percentage calculation
    final totalKm = walkingKm + cyclingKm + busKm;

    // Green color variations
    const defaultGreen = Color.fromARGB(255, 179, 255, 0);
    const lighterGreen = Color.fromARGB(200, 200, 255, 120);
    const darkerGreen = Color.fromARGB(255, 100, 200, 0);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color.fromARGB(161, 27, 27, 27),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Distances achieved this week by various methods:',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontFamily: 'Inter',
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              DistanceItemBox(
                distance: '${walkingKm}km',
                method: 'by Walking',
                imagePath: 'assets/images/tabler--run.png',
                iconHeight: 40,
              ),
              DistanceItemBox(
                distance: '${cyclingKm}km',
                method: 'by Cycling',
                imagePath: 'assets/images/ion--bicycle.png',
                iconHeight: 40,
              ),
              DistanceItemBox(
                distance: '${busKm}km',
                method: 'by Bus',
                imagePath: 'assets/images/maki--bus.png',
                iconHeight: 40,
              ),
            ],
          ),
          const SizedBox(height: 60),
          SizedBox(
            height: 250,
            width: 500,
            child: PieChart(
              PieChartData(
                sections: [
                  PieChartSectionData(
                    value: totalKm > 0 ? (walkingKm / totalKm) * 100 : 0,
                    color: defaultGreen,
                    radius: 100,
                    title: 'Walking',
                    titleStyle: const TextStyle(
                      color: Color.fromARGB(255, 0, 0, 0),
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  PieChartSectionData(
                    value: totalKm > 0 ? (cyclingKm / totalKm) * 100 : 0,
                    color: lighterGreen,
                    radius: 100,
                    title: 'Cycling',
                    titleStyle: const TextStyle(
                      color: Color.fromARGB(255, 0, 0, 0),
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  PieChartSectionData(
                    value: totalKm > 0 ? (busKm / totalKm) * 100 : 0,
                    color: darkerGreen,
                    radius: 100,
                    title: 'Bus',
                    titleStyle: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color.fromARGB(255, 0, 0, 0),
                      fontSize: 14,
                    ),
                  ),
                ],
                sectionsSpace: 4, // Space between sections
                centerSpaceRadius: 50, // Empty space in the center
                borderData: FlBorderData(show: false),
              ),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

class DistanceItemBox extends StatelessWidget {
  final String distance;
  final String method;
  final String imagePath;
  final double iconHeight;

  const DistanceItemBox({
    super.key,
    required this.distance,
    required this.method,
    required this.imagePath,
    required this.iconHeight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      width: 100,
      decoration: BoxDecoration(
        color: const Color.fromARGB(161, 27, 27, 27),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Image.asset(
            imagePath,
            height: iconHeight,
          ),
          const SizedBox(height: 10),
          Text(
            distance,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              fontFamily: 'Inter',
              letterSpacing: -0.5,
              height: 1.2,
            ),
          ),
          Text(
            method,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontFamily: 'Inter',
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
