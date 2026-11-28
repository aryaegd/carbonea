import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CustomSlider extends StatefulWidget {
  final double sliderGap;

  const CustomSlider({super.key, this.sliderGap = 10.0});

  @override
  _CustomSliderState createState() => _CustomSliderState();
}

class _CustomSliderState extends State<CustomSlider> {
  late PageController _pageController;
  late Timer _timer;
  int _currentPage = 0;
  late Future<Map<String, dynamic>> _weeklyData;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _startAutoSlide();
    _weeklyData = fetchWeeklyData(); // Fetch weekly data
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _startAutoSlide() {
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_currentPage < 2) {
        _currentPage++;
      } else {
        _currentPage = 0;
      }

      _pageController.animateToPage(
        _currentPage,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    });
  }

  Future<Map<String, dynamic>> fetchWeeklyData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return {
        'totalDistance': 0.0,
        'averageCalories': 0.0,
        'totalCarbonSaved': 0.0,
      };
    }

    final userId = user.uid;
    final now = DateTime.now();
    final startOfWeek = DateTime(
        now.year, now.month, now.day - now.weekday + 1); // Start of the week
    final endOfWeek =
        startOfWeek.add(const Duration(days: 7)); // End of the week

    final snapshot = await FirebaseFirestore.instance
        .collection('journey')
        .where('user_id', isEqualTo: userId)
        .where('date', isGreaterThanOrEqualTo: startOfWeek)
        .where('date', isLessThanOrEqualTo: endOfWeek)
        .get();

    double totalDistance = 0.0;
    double totalCalories = 0.0;
    double totalCarbonSaved = 0.0;
    int daysCount = 0;

    for (var doc in snapshot.docs) {
      final data = doc.data();

      final distance = data['distance_km'] is num
          ? (data['distance_km'] as num).toDouble()
          : 0.0;
      final calories =
          data['calori'] is num ? (data['calori'] as num).toDouble() : 0.0;
      final carbonSaved = data['carbon_prevented'] is num
          ? (data['carbon_prevented'] as num).toDouble()
          : 0.0;

      totalDistance += distance;
      totalCalories += calories;
      totalCarbonSaved += carbonSaved / 1000; // Convert grams to kilograms
      daysCount++;
    }

    final averageCalories = daysCount > 0 ? totalCalories / daysCount : 0.0;

    // Mengembalikan data dengan default nilai jika kosong
    return {
      'totalDistance': totalDistance,
      'averageCalories': averageCalories,
      'totalCarbonSaved': totalCarbonSaved,
    };
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _weeklyData,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return const Text(
            'Error fetching data',
            style: TextStyle(color: Colors.red),
          );
        }

        final data = snapshot.data ??
            {
              'totalDistance': 0,
              'averageCalories': 0,
              'totalCarbonSaved': 0,
            };

        return Container(
          color: const Color.fromARGB(
              0, 27, 27, 27), // Set the background color to green
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // PageView with auto sliding
              SizedBox(
                height: 220,
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (int page) {
                    setState(() {
                      _currentPage = page;
                    });
                  },
                  children: [
                    _buildSlider(
                      number: data['totalDistance'],
                      title: 'Total Distance This Week',
                      description:
                          'Awesome! You’ve walked, cycled, and taken the bus for a total of ${data['totalDistance'].toStringAsFixed(1)} km this week!',
                      unit: 'km',
                      useDecimal: true, // Use decimal for this slider
                    ),
                    _buildSlider(
                      number: data['averageCalories'],
                      title: 'Average Calories Burned per Day',
                      description:
                          'Nice work! You’ve burned an average of ${data['averageCalories'].toInt()} calories per day.',
                      unit: 'cal',
                      useDecimal: false, // Do not use decimal for this slider
                    ),
                    _buildSlider(
                      number: data['totalCarbonSaved'],
                      title: 'Carbon Savings This Week',
                      description:
                          'You’ve saved ${data['totalCarbonSaved'].toStringAsFixed(1)} kg of CO₂ this week. Great job helping the planet!',
                      unit: 'kg',
                      useDecimal: true, // Use decimal for this slider
                    ),
                  ],
                ),
              ),

              // Page indicators at the bottom
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  3, // Total of 3 pages
                  (index) {
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: _currentPage == index ? 40 : 10,
                      height: 10,
                      margin:
                          EdgeInsets.symmetric(horizontal: widget.sliderGap),
                      decoration: BoxDecoration(
                        color: _currentPage == index
                            ? Colors.green
                            : const Color.fromARGB(255, 184, 184, 184),
                        borderRadius: BorderRadius.circular(5),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSlider({
    required double number,
    required String title,
    required String description,
    required String unit,
    required bool useDecimal,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 179, 255, 0),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisAlignment:
            MainAxisAlignment.spaceEvenly, // Distribute items evenly
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            useDecimal
                ? '${number.toStringAsFixed(1)}$unit' // Show 2 decimals
                : '${number.toInt()}$unit', // Show as integer
            style: const TextStyle(
              fontSize: 60,
              fontWeight: FontWeight.w900,
              fontFamily: 'Inter',
              letterSpacing: -0.5,
              height: 0.7,
              color: Colors.black
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black,
              letterSpacing: -0.5,
            ),
          ),
          Text(
            description,
            style: const TextStyle(
              fontSize: 14,
              color: Color.fromARGB(255, 40, 40, 40),
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }
}
