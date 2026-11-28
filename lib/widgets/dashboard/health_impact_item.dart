import 'package:flutter/material.dart';

class HealthImpactItem extends StatelessWidget {
  final String label;
  final String value;
  final String satuan;

  const HealthImpactItem({
    super.key,
    required this.label,
    required this.value,
    required this.satuan,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        RichText(
          text: TextSpan(
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 35,
              color: Colors.white,
              letterSpacing: 0,
            ),
            children: [
              TextSpan(
                text: value,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  letterSpacing: -1,
                ),
              ),
              TextSpan(
                text: satuan,
                style: const TextStyle(
                  fontWeight: FontWeight.normal, // Satuan tidak bold
                  fontSize: 18, // Ukuran lebih kecil untuk satuan
                ),
              ),
            ],
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Colors.grey,
            fontFamily: 'Inter',
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
