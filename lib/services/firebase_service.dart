import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_application_1/services/weekly_challenge_seervice.dart';

/// Log hanya di debug build supaya userId dan stats tidak muncul di release.
void _log(String message) {
  if (kDebugMode) debugPrint(message);
}

class FirebaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final WeeklyChallengeService _challengeService = WeeklyChallengeService();

  Future<void> sendActivityData({
    required String userId,
    required double distance,
    required String duration,
    required double carbonReduced,
    required String movementMethod,
  }) async {
    try {
      // Validasi userId
      if (userId.isEmpty) {
        _log('Error: userId is empty');
        return;
      }

      // Format data
      double formattedDistance = double.parse(distance.toStringAsFixed(2));
      double formattedCarbonReduced = double.parse(carbonReduced.toStringAsFixed(2));
      double calories = calculateCalories(movementMethod, distance);
      double formattedCalories = double.parse(calories.toStringAsFixed(2));
      
      // Convert duration string to minutes
      int durationInMinutes = _convertDurationToMinutes(duration);

      _log('--- Sending Activity Data ---');
      _log('User ID: $userId');
      _log('Distance: $formattedDistance km');
      _log('Duration: $durationInMinutes minutes');
      _log('Carbon Reduced: $formattedCarbonReduced kg');
      _log('Calories Burned: $formattedCalories');
      _log('Movement Method: $movementMethod');

      // Pastikan document user sudah diinisialisasi
      await _initializeUserDocument(userId);

      // Get active weekly challenge for the movement method
      QuerySnapshot challengeSnapshot = await _db
          .collection('weekly_challenges')
          .where('movement_method', isEqualTo: movementMethod)
          .where('status', isEqualTo: 'active')
          .get();

      if (challengeSnapshot.docs.isNotEmpty) {
        // Add activity data to participants subcollection for each active challenge
        for (var challengeDoc in challengeSnapshot.docs) {
          String challengeId = challengeDoc.id;
          DocumentReference participantRef = _db
              .collection('weekly_challenges')
              .doc(challengeId)
              .collection('participants')
              .doc(userId);

          _log('Activity added to weekly challenge participant: $challengeId');
        }
      }

      // Tambahkan data ke koleksi 'journey'
      var documentRef = await _db.collection('journey').add({
        'user_id': userId,
        'distance_km': formattedDistance,
        'duration_minute': durationInMinutes,
        'carbon_prevented': formattedCarbonReduced,
        'movement_method': movementMethod,
        'calori': formattedCalories,
        'date': DateTime.now(),
      });

      _log('Journey data added successfully with ID: ${documentRef.id}');

      // Update user stats
      DocumentReference userRef = _db.collection('users').doc(userId);
      await _db.runTransaction((transaction) async {
        DocumentSnapshot snapshot = await transaction.get(userRef);
        Map<String, dynamic> data = snapshot.data() as Map<String, dynamic>? ?? {};
        
        // Get existing values with null safety
        double oldDistance = (data['total_distance'] ?? 0.0).toDouble();
        double oldCarbon = (data['total_carbon_prevented'] ?? 0.0).toDouble();
        double oldCalories = (data['total_calori'] ?? 0.0).toDouble();
        double oldPoints = (data['total_points'] ?? 0.0).toDouble();
        
        // Initialize or get existing journeyStats
        Map<String, double> journeyStats = 
          (data['journeyStats'] as Map<String, dynamic>? ?? {})
          .map((key, value) => MapEntry(key, (value ?? 0.0).toDouble()));

        _log('--- Current User Stats ---');
        _log('Total Distance: $oldDistance km');
        _log('Total Carbon Prevented: $oldCarbon kg');
        _log('Total Calories: $oldCalories');
        _log('Total Points: $oldPoints');
        _log('Journey Stats: $journeyStats');

        // Update stats
        double updatedDistance = oldDistance + formattedDistance;
        double updatedCarbon = oldCarbon + formattedCarbonReduced;
        double updatedCalories = oldCalories + formattedCalories;
        double updatedPoints = oldPoints + formattedCarbonReduced; // Points increase sama dengan carbonReduced

        // Update journey stats for specific movement method
        journeyStats[movementMethod] = (journeyStats[movementMethod] ?? 0.0) + formattedDistance;

        _log('--- Updated User Stats ---');
        _log('Updated Total Distance: $updatedDistance km');
        _log('Updated Total Carbon Prevented: $updatedCarbon kg');
        _log('Updated Total Calories: $updatedCalories');
        _log('Updated Total Points: $updatedPoints');
        _log('Updated Journey Stats: $journeyStats');

        // Set updated values
        transaction.set(userRef, {
          'total_distance': updatedDistance,
          'total_carbon_prevented': updatedCarbon,
          'total_calori': updatedCalories,
          'total_points': updatedPoints,
          'journeyStats': journeyStats,
        }, SetOptions(merge: true));
      });

      _log('User stats updated successfully for userId=$userId');

      // Update weekly challenges
      await updateWeeklyChallenge(
        userId: userId,
        distance: formattedDistance,
        movementMethod: movementMethod
      );

      await addParticipantToWeeklyChallenge(
        userId: userId,
        distance: formattedDistance,
        movementMethod: movementMethod
      );

      await _challengeService.updateParticipantProgress(
        userId: userId,
        distance: formattedDistance,
        movementMethod: movementMethod,
      );

    } catch (e) {
      _log('Error sending activity data: $e');
      rethrow;
    }
  }

  Future<void> _initializeUserDocument(String userId) async {
    try {
      DocumentReference userRef = _db.collection('users').doc(userId);
      DocumentSnapshot snapshot = await userRef.get();

      if (!snapshot.exists) {
        await userRef.set({
          'total_distance': 0.0,
          'total_carbon_prevented': 0.0,
          'total_calori': 0.0,
          'total_points': 0.0,
          'journeyStats': {},
          'created_at': DateTime.now(),
        });
        _log('Initialized new user document for userId=$userId');
      }
    } catch (e) {
      _log('Error initializing user document: $e');
      rethrow;
    }
  }

  Future<void> addParticipantToWeeklyChallenge({
    required String userId,
    required double distance,
    required String movementMethod,
  }) async {
    try {
      _log('--- Adding Participant to Weekly Challenge ---');
      _log('User ID: $userId');
      _log('Distance to Add: $distance km');
      _log('Movement Method: $movementMethod');

      QuerySnapshot challengeSnapshot = await _db
          .collection('weekly_challenges')
          .where('movement_method', isEqualTo: movementMethod)
          .where('status', isEqualTo: 'active')
          .get();

      if (challengeSnapshot.docs.isEmpty) {
        _log('No active weekly challenge found for movement method: $movementMethod');
        return;
      }

      for (var challengeDoc in challengeSnapshot.docs) {
        String challengeId = challengeDoc.id;
        double targetDistance = (challengeDoc['distance_target_km'] ?? 0.0).toDouble();

        _log('Processing Challenge ID: $challengeId');
        _log('Target Distance: $targetDistance km');

        DocumentReference participantRef = _db
            .collection('weekly_challenges')
            .doc(challengeId)
            .collection('participants')
            .doc(userId);

        await _db.runTransaction((transaction) async {
          DocumentSnapshot participantSnapshot = await transaction.get(participantRef);
          Map<String, dynamic> data = participantSnapshot.data() as Map<String, dynamic>? ?? {};

          double currentDistance = (data['distance_covered_km'] ?? 0.0).toDouble();
          bool rewardClaimed = data['reward_claimed'] ?? false;
          String status = data['status'] ?? 'In Progress';

          double updatedDistance = currentDistance + distance;
          String updatedStatus = updatedDistance >= targetDistance ? 'Completed' : 'In Progress';

          _log('--- Updated Participant Data ---');
          _log('Updated Distance: $updatedDistance km');
          _log('Updated Status: $updatedStatus');

          transaction.set(
            participantRef,
            {
              'distance_covered_km': updatedDistance,
              'reward_claimed': rewardClaimed,
              'status': updatedStatus,
              'last_updated': DateTime.now(),
            },
            SetOptions(merge: true),
          );
        });

        _log('Participant data updated successfully for challenge ID: $challengeId');
      }
    } catch (e) {
      _log('Error updating participant in weekly challenge: $e');
      rethrow;
    }
  }

  Future<void> updateWeeklyChallenge({
    required String userId,
    required double distance,
    required String movementMethod,
  }) async {
    try {
      QuerySnapshot challengeSnapshot = await _db
          .collection('weekly_challenges')
          .where('movement_method', isEqualTo: movementMethod)
          .where('status', isEqualTo: 'active')
          .get();

      for (var challengeDoc in challengeSnapshot.docs) {
        await _db.runTransaction((transaction) async {
          DocumentSnapshot snapshot = await transaction.get(challengeDoc.reference);
          Map<String, dynamic> data = snapshot.data() as Map<String, dynamic>;

          double currentTotal = (data['total_distance_covered'] ?? 0.0).toDouble();
          int currentParticipants = (data['total_participants'] ?? 0).toInt();

          transaction.update(challengeDoc.reference, {
            'total_distance_covered': currentTotal + distance,
            'last_updated': DateTime.now(),
          });
        });
      }
    } catch (e) {
      _log('Error updating weekly challenge: $e');
      rethrow;
    }
  }

  double calculateCalories(String method, double distance) {
    switch (method.toLowerCase()) {
      case 'walking':
        return distance * 50.0;
      case 'bike':
        return distance * 30.0;
      case 'bus':
        return distance * 10.0;
      default:
        return 0.0;
    }
  }

  int _convertDurationToMinutes(String duration) {
    try {
      // Format should be "mm:ss mins"
      String timeStr = duration.split(' ')[0]; // Get "mm:ss" part
      List<String> parts = timeStr.split(':');
      if (parts.length != 2) {
        _log('Invalid duration format: $duration');
        return 0;
      }
      
      int minutes = int.parse(parts[0]);
      int seconds = int.parse(parts[1]);
      
      return minutes + (seconds >= 30 ? 1 : 0); // Round up if seconds >= 30
    } catch (e) {
      _log('Error converting duration: $e');
      return 0;
    }
  }
}