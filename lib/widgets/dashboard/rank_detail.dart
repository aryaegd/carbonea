import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RankDetail extends StatelessWidget {
  const RankDetail({super.key});

  Future<Map<String, dynamic>> getRankData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception("User not logged in");
    }

    final userDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    if (!userDoc.exists) {
      throw Exception("User document not found");
    }

    final userData = userDoc.data() ?? {};
    final rankName = userData['rank'] as String? ?? 'starter';

    final rankDoc = await FirebaseFirestore.instance
        .collection('ranks')
        .doc(rankName)
        .get();

    if (!rankDoc.exists) {
      throw Exception("Rank document not found");
    }

    return rankDoc.data() ?? {};
  }

  Future<Map<String, dynamic>> getUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception("User not logged in");
    }

    final userDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    if (!userDoc.exists) {
      throw Exception("User document not found");
    }

    return userDoc.data() ?? {};
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: Future.wait([getRankData(), getUserData()]),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final data = snapshot.data as List?;
        if (data == null ||
            data.isEmpty ||
            data[0] == null ||
            data[1] == null) {
          return const Center(child: Text("Data not found"));
        }

        final rankData = data[0] as Map<String, dynamic>;
        final userData = data[1] as Map<String, dynamic>;

        final thresholds = rankData['thresholds'] as Map<String, dynamic>;
        print("DEBUG: thresholds = $thresholds");
        for (var entry in thresholds.entries) {
          print(
              "DEBUG: key = ${entry.key}, value = ${entry.value}, type = ${entry.value.runtimeType}");
        }

        final journeyStats = userData['journeyStats'] as Map<String, dynamic>;

        // Hitung progress untuk setiap kategori
        double calculateProgress(String type) {
          final threshold = thresholds[type] is String
              ? double.tryParse(thresholds[type] as String) ?? 0.0
              : (thresholds[type] as num?)?.toDouble() ?? 0.0;

          final userStat = journeyStats[type] is String
              ? double.tryParse(journeyStats[type] as String) ?? 0.0
              : (journeyStats[type] as num?)?.toDouble() ?? 0.0;

          debugPrint(
              'DEBUG: Progress for $type: userStat = $userStat, threshold = $threshold');

          return (userStat >= threshold ? threshold : userStat) /
              (threshold > 0 ? threshold : 1.0);
        }

        final walkingProgress = calculateProgress('walking');
        final cyclingProgress = calculateProgress('cycling');
        final busProgress = calculateProgress('bus');

        final badgeImagePath =
            'assets/images/rank/${rankData['badgeImageName']}';

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              "My Rank",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            backgroundColor: Colors.black,
            iconTheme: const IconThemeData(color: Colors.white),
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Badge Image
                  Image.asset(
                    badgeImagePath,
                    width: 120,
                    height: 120,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 20),
                  // Rank Name
                  Text(
                    rankData['name'] ?? 'Unknown Rank',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Rank Details Card
                  Card(
                    color: Colors.black,
                    elevation: 5,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: const BorderSide(
                        color: Color.fromARGB(255, 179, 255, 0),
                        width: 2.0,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildProgressRow(
                            "Walking",
                            walkingProgress,
                            journeyStats['walking'] is String
                                ? double.tryParse(
                                        journeyStats['walking'] as String) ??
                                    0.0
                                : (journeyStats['walking'] as num?)
                                        ?.toDouble() ??
                                    0.0,
                          ),
                          const SizedBox(height: 20),
                          _buildProgressRow(
                            "Cycling",
                            cyclingProgress,
                            journeyStats['cycling'] is String
                                ? double.tryParse(
                                        journeyStats['cycling'] as String) ??
                                    0.0
                                : (journeyStats['cycling'] as num?)
                                        ?.toDouble() ??
                                    0.0,
                          ),
                          const SizedBox(height: 20),
                          _buildProgressRow(
                            "Bus",
                            busProgress,
                            journeyStats['bus'] is String
                                ? double.tryParse(
                                        journeyStats['bus'] as String) ??
                                    0.0
                                : (journeyStats['bus'] as num?)?.toDouble() ??
                                    0.0,
                          ),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _buildThresholdColumn(
                                "Walking",
                                thresholds['walking'] is String
                                    ? double.tryParse(
                                            thresholds['walking'] as String) ??
                                        0.0
                                    : (thresholds['walking'] as num?)
                                            ?.toDouble() ??
                                        0.0,
                              ),
                              _buildThresholdColumn(
                                "Cycling",
                                thresholds['cycling'] is String
                                    ? double.tryParse(
                                            thresholds['cycling'] as String) ??
                                        0.0
                                    : (thresholds['cycling'] as num?)
                                            ?.toDouble() ??
                                        0.0,
                              ),
                              _buildThresholdColumn(
                                "Bus",
                                thresholds['bus'] is String
                                    ? double.tryParse(
                                            thresholds['bus'] as String) ??
                                        0.0
                                    : (thresholds['bus'] as num?)?.toDouble() ??
                                        0.0,
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            "Complete these missions to achieve higher rank!",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          backgroundColor: Colors.black,
        );
      },
    );
  }

  Widget _buildProgressRow(String title, double progress, double userStat) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 5),
        LinearProgressIndicator(
          value: progress,
          backgroundColor: Colors.grey[800],
          valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
          minHeight: 8,
        ),
        const SizedBox(height: 5),
        Text(
          '${userStat.toStringAsFixed(1)} km',
          style: const TextStyle(fontSize: 14, color: Colors.white70),
        ),
      ],
    );
  }

  Widget _buildThresholdColumn(String title, double value) {
    print("DEBUG: Building column for $title with value = $value");
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            color: Colors.white70,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          '${value.toStringAsFixed(1)} km',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}
