import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class ActivityHistoryByDate extends StatefulWidget {
  final DateTime selectedDate;

  const ActivityHistoryByDate({super.key, required this.selectedDate});

  @override
  _ActivityHistoryByDateState createState() => _ActivityHistoryByDateState();
}

class _ActivityHistoryByDateState extends State<ActivityHistoryByDate> {
  List<Map<String, dynamic>> _activityHistory = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchActivityHistory();
  }

  @override
  void didUpdateWidget(ActivityHistoryByDate oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Cek apakah tanggal yang dipilih berubah
    if (widget.selectedDate != oldWidget.selectedDate) {
      _fetchActivityHistory(); // Perbarui data ketika tanggal berubah
    }
  }

  Future<void> _fetchActivityHistory() async {
    setState(() {
      _isLoading = true; // Tampilkan loading saat mengambil data baru
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final uid = user.uid;
      final selectedDateStart = DateTime(
        widget.selectedDate.year,
        widget.selectedDate.month,
        widget.selectedDate.day,
      );
      final selectedDateEnd = selectedDateStart.add(const Duration(days: 1));

      final querySnapshot = await FirebaseFirestore.instance
          .collection('journey')
          .where('user_id', isEqualTo: uid)
          .where('date',
              isGreaterThanOrEqualTo: Timestamp.fromDate(selectedDateStart))
          .where('date', isLessThan: Timestamp.fromDate(selectedDateEnd))
          .orderBy('date', descending: true)
          .get();

      final history = querySnapshot.docs.map((doc) {
        final data = doc.data();
        print('Firestore Data: $data'); // Debugging
        return {
          'date': (data['date'] as Timestamp).toDate(),
          'movement_method': data['movement_method'] ?? 'Unknown',
          'distance_km': data['distance_km'] ?? 0.0,
          'duration_minute': data['duration_minute'] ?? 0,
          'calori': data['calori'] ?? 0,
        };
      }).toList();

      setState(() {
        _activityHistory = history;
        _isLoading = false;
      });
    } catch (e) {
      print('Error fetching activity history: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  String _getImagePath(String movementMethod) {
    switch (movementMethod.toLowerCase()) {
      case 'walking':
        return 'assets/images/tabler--run.png';
      case 'cycling':
        return 'assets/images/ion--bicycle.png';
      default:
        return 'assets/images/maki--bus.png'; // Default icon
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    if (_activityHistory.isEmpty) {
      return const Center(
        child: Text(
          'No activity found for the selected date.',
          style: TextStyle(color: Colors.white),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _activityHistory.length,
      itemBuilder: (context, index) {
        final activity = _activityHistory[index];
        final imagePath = _getImagePath(activity['movement_method']);

        return Card(
          color: const Color(0xFF2A2A2A),
          margin: const EdgeInsets.symmetric(vertical: 8),
          child: ListTile(
            leading: Image.asset(
              imagePath,
              width: 40,
              height: 40,
            ),
            title: Text(
              activity['movement_method'],
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              'Distance: ${activity['distance_km']} km\nDuration: ${activity['duration_minute']} minutes\nCalori: ${activity['calori']}\nDate & Time: ${DateFormat('dd/MM/yyyy HH:mm').format(activity['date'])}',
              style: const TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ),
        );
      },
    );
  }
}
