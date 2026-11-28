import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../screens/WeeklyChallengesDetailsScreen.dart';

class WeeklyChallengesSection extends StatefulWidget {
  const WeeklyChallengesSection({super.key});

  @override
  State<WeeklyChallengesSection> createState() =>
      _WeeklyChallengesSectionState();
}

class _WeeklyChallengesSectionState extends State<WeeklyChallengesSection> {
  Future<List<Map<String, dynamic>>> fetchWeeklyChallenges() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception("User not logged in");
    }

    final challenges =
        await FirebaseFirestore.instance.collection('weekly_challenges').get();

    final List<Map<String, dynamic>> data = [];
    for (var doc in challenges.docs) {
      final challenge = doc.data();
      final participantDoc =
          await doc.reference.collection('participants').doc(user.uid).get();

      // Status peserta
      String status = "Not Started";
      double progress = 0.0;

      if (participantDoc.exists) {
        final participant = participantDoc.data()!;
        final distanceCovered = participant['distance_covered_km'] ?? 0.0;
        final target = challenge['distance_target_km'] ?? 1.0;

        progress = (distanceCovered / target).clamp(0.0, 1.0);
        if (progress == 1.0) {
          status = "Done";
        } else if (progress > 0.0) {
          status = "In Progress";
        }
      }

      data.add({
        "title": challenge['title'] ?? '',
        "reward_point": challenge['reward_point'] ?? 0,
        "progress": progress,
        "status": status,
      });
    }

    // Urutkan berdasarkan status
    data.sort((a, b) {
      const statusOrder = {"In Progress": 0, "Not Started": 1, "Done": 2};
      return statusOrder[a['status']]!.compareTo(statusOrder[b['status']]!);
    });

    return data.take(3).toList(); // Ambil 3 challenge teratas
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: fetchWeeklyChallenges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final challenges = snapshot.data ?? [];

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color.fromARGB(161, 27, 27, 27),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Text(
                        '💪 ',
                        style: TextStyle(fontSize: 20),
                      ),
                      Text(
                        'Weekly Challenges',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 25,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.chevron_right,
                      color: Colors.white,
                      size: 32,
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const WeeklyChallengesDetailsScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 15),
              ...challenges.map((challenge) {
                final statusColor = challenge['status'] == "In Progress"
                    ? Colors.yellow
                    : challenge['status'] == "Not Started"
                        ? Colors.white
                        : Colors.green;

                return Column(
                  children: [
                    ChallengeItem(
                      borderColor: statusColor,
                      text: challenge['title'],
                      points: '+${challenge['reward_point']} pts',
                      textColor: statusColor,
                    ),
                    const SizedBox(height: 10),
                  ],
                );
              }).toList(),
            ],
          ),
        );
      },
    );
  }
}

// Challenge Item Component
class ChallengeItem extends StatelessWidget {
  final Color borderColor;
  final String text;
  final String points;
  final Color textColor;

  const ChallengeItem({
    super.key,
    required this.borderColor,
    required this.text,
    required this.points,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: borderColor,
          width: 2,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: textColor,
                fontFamily: 'Inter',
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Text(
            points,
            style: TextStyle(
              color: textColor,
              fontFamily: 'Inter',
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
