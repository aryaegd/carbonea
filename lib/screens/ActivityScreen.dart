import 'package:flutter/material.dart';
import '../widgets/activity/AddNewActivityButton.dart';
import '../widgets/activity/CustomSlider.dart';
import '../widgets/dashboard/distance-category.dart';
import '../widgets/activity/ActivityHistoryByDate.dart'; // Import widget baru
import 'package:flutter_application_1/screens/new_activity_screen.dart';


class StartActivityScreen extends StatefulWidget {
  final Map<String, dynamic> data;

  const StartActivityScreen({super.key, required this.data});

  @override
  _StartActivityScreenState createState() => _StartActivityScreenState();
}

class _StartActivityScreenState extends State<StartActivityScreen> {
  DateTime? _selectedDate; // Tanggal yang dipilih user

  @override
  Widget build(BuildContext context) {
    if (widget.data.isEmpty) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          'Activity Screen',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CustomSlider(),
            const SizedBox(height: 20),
            AddNewActivityButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NewActivityScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            const DistanceAchievedSection(),
            const SizedBox(height: 20),
            _buildDatePicker(),
            const SizedBox(height: 20),
            if (_selectedDate != null)
              ActivityHistoryByDate(
                  selectedDate: _selectedDate!), // Widget baru
            const SizedBox(
              height: 60,
            )
          ],
        ),
      ),
    );
  }

  Widget _buildDatePicker() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Select Date:',
          style: TextStyle(color: Colors.white, fontSize: 16),
        ),
        TextButton(
          onPressed: _pickDate,
          child: Text(
            _selectedDate != null
                ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'
                : 'Choose Date',
            style: const TextStyle(color: Colors.greenAccent),
          ),
        ),
      ],
    );
  }

  Future<void> _pickDate() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark(), // Tema gelap untuk DatePicker
          child: child!,
        );
      },
    );

    if (pickedDate != null && pickedDate != _selectedDate) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }
}
