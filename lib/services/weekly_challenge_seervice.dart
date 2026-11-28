import 'package:cloud_firestore/cloud_firestore.dart';

class WeeklyChallengeService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> updateParticipantProgress({
    required String userId,
    required double distance,
    required String movementMethod,
  }) async {
    try {
      print('Starting participant progress update...');
      print('User ID: $userId');
      print('Distance to add: $distance km');
      print('Movement method: $movementMethod');

      // 1. Cari weekly challenge yang aktif sesuai movement method
      QuerySnapshot challengeSnapshot = await _db
          .collection('weekly_challenges')
          .where('movement_method', isEqualTo: movementMethod)
          .where('status', isEqualTo: 'active')
          .get();

      if (challengeSnapshot.docs.isEmpty) {
        print('No active weekly challenge found for $movementMethod');
        return;
      }

      // 2. Proses setiap challenge yang aktif (biasanya hanya 1)
      for (var challengeDoc in challengeSnapshot.docs) {
        String challengeId = challengeDoc.id;
        double targetDistance = (challengeDoc['distance_target_km'] as num).toDouble();
        print('Processing challenge ID: $challengeId');
        print('Target distance: $targetDistance km');

        // 3. Referensi ke dokumen participant
        DocumentReference participantRef = _db
            .collection('weekly_challenges')
            .doc(challengeId)
            .collection('participants')
            .doc(userId);

        // 4. Gunakan transaction untuk update data secara aman
        await _db.runTransaction((transaction) async {
          DocumentSnapshot participantDoc = await transaction.get(participantRef);

          if (!participantDoc.exists) {
            // 5a. Jika participant belum ada, buat baru
            print('Creating new participant record');
            transaction.set(participantRef, {
              'distance_covered_km': distance,
              'reward_claimed': false,
              'status': distance >= targetDistance ? 'Completed' : 'In Progress',
              'last_updated': FieldValue.serverTimestamp(),
            });
          } else {
            // 5b. Jika participant sudah ada, update
            Map<String, dynamic> currentData = 
                participantDoc.data() as Map<String, dynamic>;
            
            double currentDistance = 
                (currentData['distance_covered_km'] ?? 0.0).toDouble();
            double newTotalDistance = currentDistance + distance;
            
            print('Updating existing participant record');
            print('Current distance: $currentDistance km');
            print('New total distance: $newTotalDistance km');

            transaction.update(participantRef, {
              'distance_covered_km': newTotalDistance,
              'status': newTotalDistance >= targetDistance ? 'Completed' : 'In Progress',
              'last_updated': FieldValue.serverTimestamp(),
            });
          }
        });

        print('Successfully updated participant progress in challenge $challengeId');
      }

    } catch (e) {
      print('Error updating participant progress: $e');
      throw Exception('Failed to update participant progress: $e');
    }
  }

  Future<bool> isParticipantCompleted(String userId, String challengeId) async {
    try {
      DocumentSnapshot participantDoc = await _db
          .collection('weekly_challenges')
          .doc(challengeId)
          .collection('participants')
          .doc(userId)
          .get();

      if (!participantDoc.exists) return false;

      Map<String, dynamic> data = participantDoc.data() as Map<String, dynamic>;
      return data['status'] == 'Completed';
    } catch (e) {
      print('Error checking participant status: $e');
      return false;
    }
  }
}