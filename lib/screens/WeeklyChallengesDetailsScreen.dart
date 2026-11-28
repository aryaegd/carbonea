import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class WeeklyChallengesDetailsScreen extends StatefulWidget {
  const WeeklyChallengesDetailsScreen({super.key});

  @override
  _WeeklyChallengesDetailsScreenState createState() =>
      _WeeklyChallengesDetailsScreenState();
}

class _WeeklyChallengesDetailsScreenState
    extends State<WeeklyChallengesDetailsScreen> {
  late Future<List<Map<String, dynamic>>> _challengesFuture;

  @override
  void initState() {
    super.initState();
    _challengesFuture = fetchWeeklyChallenges();
  }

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
      bool rewardClaimed = false;

      if (participantDoc.exists) {
        final participant = participantDoc.data()!;
        final distanceCovered = participant['distance_covered_km'] ?? 0.0;
        final target = challenge['distance_target_km'] ?? 1.0;

        progress = (distanceCovered / target).clamp(0.0, 1.0);
        rewardClaimed = participant['reward_claimed'] ?? false;

        if (rewardClaimed) {
          status = "Claimed";
        } else if (progress == 1.0) {
          status = "Done";
        } else if (progress > 0.0) {
          status = "In Progress";
        }
      }

      data.add({
        "id": doc.id,
        "title": challenge['title'] ?? '',
        "reward_point": challenge['reward_point'] ?? 0,
        "progress": progress,
        "status": status,
        "reward_claimed": rewardClaimed,
      });
    }

    return data;
  }

  Future<void> refreshChallenges() async {
    setState(() {
      _challengesFuture = fetchWeeklyChallenges();
    });
  }

  Future<void> claimReward(
      BuildContext context, String challengeId, int reward) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception("User not logged in");
    }

    final userDoc =
        FirebaseFirestore.instance.collection('users').doc(user.uid);

    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final userSnapshot = await transaction.get(userDoc);
      if (!userSnapshot.exists) {
        throw Exception("User document not found");
      }

      final currentPoints = userSnapshot['total_points'] ?? 0;
      transaction.update(userDoc, {'total_points': currentPoints + reward});

      // Tandai challenge sebagai diklaim
      final participantDoc = FirebaseFirestore.instance
          .collection('weekly_challenges')
          .doc(challengeId)
          .collection('participants')
          .doc(user.uid);

      transaction.update(participantDoc, {'reward_claimed': true});
    });

    // Update status langsung di UI
    setState(() {
      _challengesFuture = _challengesFuture.then((challenges) {
        return challenges.map((challenge) {
          if (challenge['id'] == challengeId) {
            challenge['status'] = 'Claimed';
            challenge['reward_claimed'] = true;
          }
          return challenge;
        }).toList();
      });
    });

    // Tampilkan popup sukses
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Success"),
          content: const Text("Reward claimed successfully!"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: const Text(
          'Weekly Challenges',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _challengesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final challenges = snapshot.data ?? [];
          final inProgress =
              challenges.where((c) => c['status'] == 'In Progress').toList();
          final notStarted =
              challenges.where((c) => c['status'] == 'Not Started').toList();
          final done = challenges.where((c) => c['status'] == 'Done').toList();
          final claimed =
              challenges.where((c) => c['status'] == 'Claimed').toList();

          return Padding(
            padding: const EdgeInsets.all(20),
            child: ListView(
              children: [
                if (inProgress.isNotEmpty)
                  _ChallengeCategory(
                    title: 'In Progress',
                    color: Colors.yellow,
                    challenges: inProgress
                        .map((c) => _ChallengeItem(
                              text: c['title'],
                              points: '+${c['reward_point']} pts',
                              progress: c['progress'],
                            ))
                        .toList(),
                  ),
                const SizedBox(height: 10),
                if (notStarted.isNotEmpty)
                  _ChallengeCategory(
                    title: 'Not Started',
                    color: Colors.white,
                    challenges: notStarted
                        .map((c) => _ChallengeItem(
                              text: c['title'],
                              points: '+${c['reward_point']} pts',
                              progress: c['progress'],
                            ))
                        .toList(),
                  ),
                const SizedBox(height: 10),
                if (done.isNotEmpty)
                  _ChallengeCategory(
                    title: 'Done',
                    color: Colors.green,
                    challenges: done
                        .map((c) => _ChallengeItem(
                              text: c['title'],
                              points: '+${c['reward_point']} pts',
                              progress: c['progress'],
                              claimButton: ElevatedButton(
                                onPressed: () async {
                                  await claimReward(
                                    context,
                                    c['id'],
                                    c['reward_point'],
                                  );
                                },
                                child: const Text("Claim"),
                              ),
                            ))
                        .toList(),
                  ),
                const SizedBox(height: 10),
                if (claimed.isNotEmpty)
                  _ChallengeCategory(
                    title: 'Claimed',
                    color: Colors.blue,
                    challenges: claimed
                        .map((c) => _ChallengeItem(
                              text: c['title'],
                              points: '+${c['reward_point']} pts',
                              progress: c['progress'],
                              claimButton: const Text(
                                "Claimed",
                                style: TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ))
                        .toList(),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ChallengeCategory extends StatelessWidget {
  final String title;
  final Color color;
  final List<_ChallengeItem> challenges;

  const _ChallengeCategory({
    required this.title,
    required this.color,
    required this.challenges,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 5,
              backgroundColor: color,
            ),
            const SizedBox(width: 10),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: challenges,
        ),
      ],
    );
  }
}

class _ChallengeItem extends StatelessWidget {
  final String text;
  final String points;
  final double progress;
  final Widget? claimButton;

  const _ChallengeItem({
    required this.text,
    required this.points,
    required this.progress,
    this.claimButton,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: progress == 1.0
              ? Colors.green
              : progress > 0.0
                  ? Colors.yellow
                  : Colors.white,
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey[800],
              valueColor: AlwaysStoppedAnimation<Color>(
                progress == 1.0
                    ? Colors.green
                    : progress > 0.0
                        ? Colors.yellow
                        : Colors.white,
              ),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            points,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (claimButton != null) ...[
            const SizedBox(height: 10),
            claimButton!,
          ],
        ],
      ),
    );
  }
}
