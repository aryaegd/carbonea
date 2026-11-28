import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_application_1/widgets/dashboard/rank_detail.dart';

class RankDisplay extends StatelessWidget {
  const RankDisplay({Key? key}) : super(key: key);

  Future<Map<String, dynamic>> getUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception("User not logged in");
    }
    final userDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    if (userDoc.exists) {
      return userDoc.data() ?? {}; // Return empty map if data is null
    } else {
      throw Exception("User document not found");
    }
  }

  Future<void> updateCurrentRankInFirebase(String newRank) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception("User not logged in");
    }

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .update({'rank': newRank});
  }

  Future<Map<String, dynamic>> getRanksData() async {
    final ranksSnapshot =
        await FirebaseFirestore.instance.collection('ranks').get();

    if (ranksSnapshot.docs.isEmpty) {
      throw Exception("No ranks data available");
    }

    final ranks = <String, dynamic>{};
    for (var doc in ranksSnapshot.docs) {
      ranks[doc.id] = doc.data();
    }
    return ranks;
  }

  String calculateRank(
      Map<String, dynamic> userData, Map<String, dynamic> ranksData) {
    final journeyStats =
        userData['journeyStats'] as Map<String, dynamic>? ?? {};

    // Konversi ke double jika data adalah string
    final walking = (journeyStats['walking'] is String)
        ? double.tryParse(journeyStats['walking']) ?? 0.0
        : journeyStats['walking'] ?? 0.0;

    final cycling = (journeyStats['cycling'] is String)
        ? double.tryParse(journeyStats['cycling']) ?? 0.0
        : journeyStats['cycling'] ?? 0.0;

    final bus = (journeyStats['bus'] is String)
        ? double.tryParse(journeyStats['bus']) ?? 0.0
        : journeyStats['bus'] ?? 0.0;

    print("DEBUG: Walking: $walking, Cycling: $cycling, Bus: $bus");

    // Ambil thresholds untuk setiap rank dan konversi ke double
    final starter = {
      'walking': double.tryParse(
              ranksData['starter']['thresholds']['walking'].toString()) ??
          0.0,
      'cycling': double.tryParse(
              ranksData['starter']['thresholds']['cycling'].toString()) ??
          0.0,
      'bus': double.tryParse(
              ranksData['starter']['thresholds']['bus'].toString()) ??
          0.0,
    };

    final pro = {
      'walking': double.tryParse(
              ranksData['pro']['thresholds']['walking'].toString()) ??
          0.0,
      'cycling': double.tryParse(
              ranksData['pro']['thresholds']['cycling'].toString()) ??
          0.0,
      'bus':
          double.tryParse(ranksData['pro']['thresholds']['bus'].toString()) ??
              0.0,
    };

    final champion = {
      'walking': double.tryParse(
              ranksData['champion']['thresholds']['walking'].toString()) ??
          0.0,
      'cycling': double.tryParse(
              ranksData['champion']['thresholds']['cycling'].toString()) ??
          0.0,
      'bus': double.tryParse(
              ranksData['champion']['thresholds']['bus'].toString()) ??
          0.0,
    };

    final legend = {
      'walking': double.tryParse(
              ranksData['legend']['thresholds']['walking'].toString()) ??
          0.0,
      'cycling': double.tryParse(
              ranksData['legend']['thresholds']['cycling'].toString()) ??
          0.0,
      'bus': double.tryParse(
              ranksData['legend']['thresholds']['bus'].toString()) ??
          0.0,
    };

    // final master = {
    //   'walking': double.tryParse(
    //           ranksData['master']['thresholds']['walking'].toString()) ??
    //       0.0,
    //   'cycling': double.tryParse(
    //           ranksData['master']['thresholds']['cycling'].toString()) ??
    //       0.0,
    //   'bus': double.tryParse(
    //           ranksData['master']['thresholds']['bus'].toString()) ??
    //       0.0,
    // };

    // Periksa dengan logika terbalik dari rank tertinggi ke terendah
    if (walking >= legend['walking'] &&
        cycling >= legend['cycling'] &&
        bus >= legend['bus']) {
      print("DEBUG: Matched Rank: master");
      return 'master';
    } else if (walking >= champion['walking'] &&
        cycling >= champion['cycling'] &&
        bus >= champion['bus']) {
      print("DEBUG: Matched Rank: legend");
      return 'legend';
    } else if (walking >= pro['walking'] &&
        cycling >= pro['cycling'] &&
        bus >= pro['bus']) {
      print("DEBUG: Matched Rank: champion");
      return 'champion';
    } else if (walking >= starter['walking'] &&
        cycling >= starter['cycling'] &&
        bus >= starter['bus']) {
      print("DEBUG: Matched Rank: pro");
      return 'pro';
    } else {
      print("DEBUG: Matched Rank: starter");
      return 'starter';
    }
  }

  double calculateProgress(
    Map<String, dynamic> userData,
    Map<String, dynamic> ranksData,
    String currentRank,
  ) {
  final journeyStats = userData['journeyStats'] as Map<String, dynamic>? ?? {};

  // Ambil threshold dari rank saat ini
  final currentThresholds = ranksData[currentRank]['thresholds'] as Map<String, dynamic>? ?? {};

  // Konversi nilai thresholds ke tipe double
  final thresholdWalking = double.tryParse(currentThresholds['walking'].toString()) ?? 0.0;
  final thresholdCycling = double.tryParse(currentThresholds['cycling'].toString()) ?? 0.0;
  final thresholdBus = double.tryParse(currentThresholds['bus'].toString()) ?? 0.0;

  // Konversi journeyStats ke tipe double
  final userWalking = (journeyStats['walking'] is String)
      ? double.tryParse(journeyStats['walking']) ?? 0.0
      : journeyStats['walking'] ?? 0.0;

  final userCycling = (journeyStats['cycling'] is String)
      ? double.tryParse(journeyStats['cycling']) ?? 0.0
      : journeyStats['cycling'] ?? 0.0;

  final userBus = (journeyStats['bus'] is String)
      ? double.tryParse(journeyStats['bus']) ?? 0.0
      : journeyStats['bus'] ?? 0.0;

  // Hitung kontribusi masing-masing stats dengan mempertimbangkan threshold
  final walkingProgress = userWalking > thresholdWalking ? thresholdWalking : userWalking;
  final cyclingProgress = userCycling > thresholdCycling ? thresholdCycling : userCycling;
  final busProgress = userBus > thresholdBus ? thresholdBus : userBus;

  // Total progress yang dicapai
  final totalProgress = walkingProgress + cyclingProgress + busProgress;

  // Total threshold untuk rank saat ini
  final totalThreshold = thresholdWalking + thresholdCycling + thresholdBus;

  // Nilai progress dalam skala 0.0 - 1.0
  return totalThreshold > 0.0 ? (totalProgress / totalThreshold) : 0.0;
}

// Fungsi untuk mendapatkan rank sebelumnya
  String getPreviousRankKey(String currentRank, List<String> rankKeys) {
    final currentIndex = rankKeys.indexOf(currentRank);
    if (currentIndex <= 0) {
      return currentRank; // Jika tidak ada rank sebelumnya, gunakan currentRank
    }
    return rankKeys[currentIndex - 1];
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: Future.wait([getUserData(), getRanksData()]),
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

        final userData = data[0] as Map<String, dynamic>;
        final ranksData = data[1] as Map<String, dynamic>;

        // Hitung rank berdasarkan journey stats
        final rankName = calculateRank(userData, ranksData);

        // Update rank ke Firebase
        updateCurrentRankInFirebase(rankName).catchError((error) {
          print("Gagal memperbarui rank ke Firebase: $error");
        });

        // Informasi rank default jika rankName tidak ditemukan
        final rankInfo = ranksData[rankName] ?? ranksData['starter'];

        final badgeImageName = rankInfo['badgeImageName'] ?? 'lvl1.png';
        final badgeImagePath = 'assets/images/rank/$badgeImageName';

        // Hitung nilai progress bar
        final progressValue = calculateProgress(userData, ranksData, rankName);

        return Card(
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
            padding: const EdgeInsets.fromLTRB(20.0, 10.0, 20.0, 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                Row(
                  children: [
                    Image.asset(
                      badgeImagePath,
                      width: 80,
                      height: 80,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                rankName.toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.arrow_forward_ios,
                                    color: Colors.white),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) =>
                                            const RankDetail()),
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10), // Spacer
                // Progress Bar Section
                const Text(
                  'Next Rank',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: progressValue,
                  backgroundColor: Colors.grey[800],
                  color: Colors.green,
                  minHeight: 10,
                ),
                const SizedBox(height: 8),
                Text(
                  '${(progressValue * 100).toStringAsFixed(1)}% Completed',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
