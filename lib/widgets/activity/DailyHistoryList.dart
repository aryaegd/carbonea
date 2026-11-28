import 'package:flutter/material.dart';

class DailyHistoryList extends StatelessWidget {
  final List<Map<String, dynamic>> dailyHistory;

  const DailyHistoryList({super.key, required this.dailyHistory});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      itemCount: dailyHistory.length,
      itemBuilder: (context, index) {
        final activity = dailyHistory[index];
        return Card(
          color: Colors.grey[850],
          margin: const EdgeInsets.symmetric(vertical: 8.0),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16.0),
            title: Text(
              'Date: ${activity['date']}',
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Walking: ${activity['walking']} km',
                  style: const TextStyle(color: Colors.white),
                ),
                Text(
                  'Cycling: ${activity['cycling']} km',
                  style: const TextStyle(color: Colors.white),
                ),
                Text(
                  'Bus: ${activity['bus']} km',
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
