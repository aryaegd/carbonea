import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class LeaderboardDetailScreen extends StatelessWidget {
  const LeaderboardDetailScreen({super.key});

  // Ambil user ID dari Firebase Authentication
  String getCurrentUserId() {
    return FirebaseAuth.instance.currentUser?.uid ?? 'unknown_user';
  }

  // Stream untuk mengambil semua data leaderboard dari Firestore
  Stream<List<Map<String, dynamic>>> fetchAllUsers() {
  return FirebaseFirestore.instance
      .collection('users')
      .orderBy('total_carbon_prevented', descending: true)
      .snapshots()
      .map((snapshot) => snapshot.docs.asMap().entries.map((entry) {
            final doc = entry.value;
            final rank = entry.key + 1;
            final data = doc.data();

            String name = data['name'] ?? 'Unknown';
            name = name.length > 20 ? '${name.substring(0, 20)}' : name;
            
            // Format points dengan 2 angka di belakang koma
            double points = (data['total_carbon_prevented'] ?? 0).toDouble();
            String formattedPoints = '${points.toStringAsFixed(2)} g';

            return {
              'rank': rank,
              'name': name,
              'points': formattedPoints,
              'userId': doc.id,
              'medalColor': rank == 1
                  ? Colors.amber
                  : (rank == 2
                      ? Colors.grey
                      : (rank == 3 ? Colors.brown : Colors.transparent)),
              'borderWidth':
                  rank <= 3 ? 2.0 : 1.0,
            };
          }).toList());
}

  @override
  Widget build(BuildContext context) {
    final currentUserId = getCurrentUserId();

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          'Leaderboard',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: fetchAllUsers(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(
              child: Text('Error fetching data',
                  style: TextStyle(color: Colors.red)),
            );
          }

          final users = snapshot.data ?? [];
          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              final isCurrentUser = user['userId'] == currentUserId;

              return _buildLeaderboardItem(
                rank: user['rank'],
                name: user['name'],
                points: user['points'],
                medalColor: user['medalColor'],
                borderWidth: user['borderWidth'],
                isCurrentUser: isCurrentUser,
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildLeaderboardItem({
    required int rank,
    required String name,
    required String points,
    required Color medalColor,
    required double borderWidth,
    required bool isCurrentUser,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        border: Border.all(
            color: rank <= 3 ? medalColor : Colors.white54, width: borderWidth),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              if (rank <= 3) // Tampilkan ikon medali hanya untuk Top 3
                Icon(
                  Icons.emoji_events,
                  color: medalColor,
                  size: 30,
                ),
              if (rank <= 3)
                const SizedBox(width: 10), // Beri jarak jika ada ikon
              Text(
                '$rank. $name${isCurrentUser ? " ⭐" : ""}', // Bintang untuk user saat ini
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Text(
            points,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
