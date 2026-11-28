import 'package:flutter/material.dart';

class MovementMethodSelector extends StatefulWidget {
  final Function(String, Color) onMethodSelected; // Callback to parent
  final bool isTracking; // If tracking is active

  const MovementMethodSelector({
    super.key,
    required this.onMethodSelected,
    required this.isTracking,
  });

  @override
  State<MovementMethodSelector> createState() => _MovementMethodSelectorState();
}

class _MovementMethodSelectorState extends State<MovementMethodSelector> {
  String? _selectedMethod; // Store selected method (e.g., 'Walk', 'Bike')
  Color? _selectedColor; // Store selected color

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (!widget.isTracking || _selectedMethod == 'walking')
            _buildMethodButton('walking', Icons.directions_walk, Colors.green),
          if (!widget.isTracking || _selectedMethod == 'cycling')
            _buildMethodButton('cycling', Icons.directions_bike, Colors.blue),
          if (!widget.isTracking || _selectedMethod == 'bus')
            _buildMethodButton('bus', Icons.directions_bus, Colors.orange),
        ],
      ),
    );
  }

  Widget _buildMethodButton(String label, IconData icon, Color color) {
    final bool isSelected = _selectedMethod == label;

    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? color : Colors.black, // Filled if selected
        side: BorderSide(color: color, width: 2), // Outline color
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      onPressed: () {
        setState(() {
          _selectedMethod = label; // Update selected method
          _selectedColor = color; // Update selected color
        });
        widget.onMethodSelected(label, color); // Notify parent
      },
      icon: Icon(icon, color: isSelected ? Colors.white : color), // White if selected
      label: Text(
        label,
        style: TextStyle(color: isSelected ? Colors.white : color), // White if selected
      ),
    );
  }
}
