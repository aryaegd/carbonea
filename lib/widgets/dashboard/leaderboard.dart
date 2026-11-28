import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_application_1/widgets/dashboard/LeaderboardDetail.dart';

class LeaderboardSection extends StatelessWidget {
  const LeaderboardSection({super.key});

  // Stream untuk mengambil 3 pengguna teratas dari Firestore
  Stream<List<Map<String, dynamic>>> fetchTopThreeUsers() {
  return FirebaseFirestore.instance
      .collection('users')
      .orderBy('total_carbon_prevented', descending: true)
      .limit(3)
      .snapshots()
      .map((snapshot) => snapshot.docs.asMap().entries.map((entry) {
            final doc = entry.value;
            final rank = entry.key + 1;
            final data = doc.data();

            String name = data['name'] ?? 'Unknown';
            name = name.length > 16 ? '${name.substring(0, 16)}' : name;
            
            // Format points dengan 2 angka di belakang koma
            double points = (data['total_carbon_prevented'] ?? 0).toDouble();
            String formattedPoints = '${points.toStringAsFixed(2)} g';

            return {
              'name': name,
              'points': formattedPoints,
              'rank': rank,
              'medalColor': rank == 1
                  ? Colors.amber
                  : (rank == 2 ? Colors.grey : Colors.brown),
            };
          }).toList());
}

  Future<String> fetchCurrentUserName() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return 'Unknown'; // Nama default jika tidak ada pengguna
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();
    return doc.data()?['name'] ?? 'Unknown';
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: fetchCurrentUserName(),
      builder: (context, currentUserSnapshot) {
        if (currentUserSnapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (currentUserSnapshot.hasError) {
          return const Center(
            child: Text(
              'Error fetching user data',
              style: TextStyle(color: Colors.red),
            ),
          );
        }

        final currentUserName = currentUserSnapshot.data ?? 'Unknown';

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
                  const Text(
                    '🏆 Leaderboard',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold),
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
                                const LeaderboardDetailScreen()),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 10),
              StreamBuilder<List<Map<String, dynamic>>>(
                stream: fetchTopThreeUsers(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return const Center(
                        child: Text('Error fetching data',
                            style: TextStyle(color: Colors.red)));
                  }

                  final users = snapshot.data ?? [];
                  return Column(
                    children: users.map((user) {
                      final isCurrentUser = user['name'] == currentUserName;
                      return LeaderboardItem(
                        rank: user['rank'],
                        name: user['name'],
                        points: user['points'],
                        medalColor: user['medalColor'],
                        isCurrentUser: isCurrentUser, // Tambahkan tanda
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class LeaderboardItem extends StatelessWidget {
  final int rank;
  final String name;
  final String points;
  final Color medalColor;
  final bool isCurrentUser; // Indikasi pengguna saat ini

  const LeaderboardItem({
    super.key,
    required this.rank,
    required this.name,
    required this.points,
    required this.medalColor,
    this.isCurrentUser = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        border: Border.all(color: medalColor, width: 2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(Icons.emoji_events, color: medalColor, size: 30),
              const SizedBox(width: 10),
              Row(
                children: [
                  Text(
                    '$rank. $name',
                    style: TextStyle(
                      fontSize: 16,
                      color: isCurrentUser ? Colors.yellow : Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (isCurrentUser) // Jika pengguna saat ini
                    const Padding(
                      padding: EdgeInsets.only(left: 5),
                      child: Icon(Icons.star, color: Colors.yellow, size: 20),
                    ),
                ],
              ),
            ],
          ),
          Text(
            points,
            style: const TextStyle(
                color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
