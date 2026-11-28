import 'package:flutter/material.dart';

class RealTimeStatisticsIndicator extends StatelessWidget {
  final double speed;

  const RealTimeStatisticsIndicator({super.key, required this.speed});

  @override
  Widget build(BuildContext context) {
    return Text(
      'Speed: ${speed.toStringAsFixed(1)} km/h',
      style: const TextStyle(
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}
