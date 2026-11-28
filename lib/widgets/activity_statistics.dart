import 'package:flutter/material.dart';

class ActivityStatistics extends StatelessWidget {
  final double distance; // Distance in kilometers
  final String duration; // Duration as a formatted string
  final double carbonReduced; // Carbon reduced in grams

  const ActivityStatistics({
    super.key,
    required this.distance,
    required this.duration,
    required this.carbonReduced,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Activity Statistics',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatistic('Distance', '${distance.toStringAsFixed(2)} km'), // Format distance to 2 decimals
              _buildStatistic('Carbon Reduced', '${carbonReduced.toStringAsFixed(1)} g'), // Format carbon
              _buildStatistic('Duration', duration),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatistic(String title, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          title,
          style: const TextStyle(color: Colors.grey, fontSize: 14),
        ),
      ],
    );
  }
}
