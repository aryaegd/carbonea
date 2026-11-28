import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'health_impact_item.dart';

class HealthImpactSection extends StatefulWidget {
  const HealthImpactSection({super.key});

  @override
  _HealthImpactSectionState createState() => _HealthImpactSectionState();
}

class _HealthImpactSectionState extends State<HealthImpactSection>
    with SingleTickerProviderStateMixin {
  int _totalCalories = 0;
  double _totalDistance = 0;
  int _totalDuration = 0;
  bool _showDetails = false;
  List<Map<String, dynamic>> _journeyDetails = [];
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _fetchTodayJourneyData();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _fetchTodayJourneyData() async {
  try {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final uid = user.uid;
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

    final querySnapshot = await FirebaseFirestore.instance
        .collection('journey')
        .where('user_id', isEqualTo: uid)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay))
        .get();

    int totalCalories = 0;
    double totalDistance = 0;
    int totalDuration = 0;
    List<Map<String, dynamic>> journeyDetails = [];

    for (var doc in querySnapshot.docs) {
      final data = doc.data();
      final movementMethod = data['movement_method'] ?? 'unknown';
      
      // Perbaikan untuk handling calories
      final dynamic rawCalories = data['calori'] ?? 0;
      final int calories = rawCalories is int 
          ? rawCalories 
          : (rawCalories as double).round();
      
      final distance = (data['distance_km'] ?? 0).toDouble();
      final duration = (data['duration_minute'] ?? 0) as int;

      totalCalories += calories;
      totalDistance += distance;
      totalDuration += duration;

      journeyDetails.add({
        'movement_method': movementMethod,
        'calories': calories,
        'distance': distance,
        'duration': duration,
      });
    }

    setState(() {
      _totalCalories = totalCalories;
      _totalDistance = totalDistance;
      _totalDuration = totalDuration;
      _journeyDetails = journeyDetails;
    });
  } catch (e) {
    print('Error fetching journey data: $e');
  }
}

  void _toggleDetails() {
    setState(() {
      _showDetails = !_showDetails;
      if (_showDetails) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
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
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text(
                    'Today’s Health Impact!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -1,
                    ),
                  ),
                  IconButton(
                    iconSize: 32,
                    icon: Icon(
                      _showDetails ? Icons.expand_less : Icons.expand_more,
                      color: Colors.white,
                    ),
                    onPressed: _toggleDetails,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  HealthImpactItem(
                    label: 'Calories Burned',
                    value: '$_totalCalories',
                    satuan: 'cal',
                  ),
                  HealthImpactItem(
                    label: 'Distance Covered',
                    value: _totalDistance.toStringAsFixed(2),
                    satuan: 'km',
                  ),
                  HealthImpactItem(
                    label: 'Activity Duration',
                    value: '$_totalDuration',
                    satuan: 'mins',
                  ),
                ],
              ),
            ],
          ),
        ),
        SizeTransition(
          sizeFactor: _animation,
          axisAlignment: -1.0,
          child: Container(
            margin: const EdgeInsets.only(top: 10),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color.fromARGB(161, 27, 27, 27),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Activity Today',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                ..._journeyDetails.map((journey) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${journey['movement_method'].toUpperCase()}',
                          style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'Calories: ${journey['calories']} cal',
                          style: const TextStyle(color: Colors.white),
                        ),
                        Text(
                          'Distance: ${journey['distance']} km',
                          style: const TextStyle(color: Colors.white),
                        ),
                        Text(
                          'Duration: ${journey['duration']} mins',
                          style: const TextStyle(color: Colors.white),
                        ),
                        const Divider(color: Colors.grey),
                      ],
                    ),
                  );
                }).toList(),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
