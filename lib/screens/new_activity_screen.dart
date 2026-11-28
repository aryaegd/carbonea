import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../widgets/activity_statistics.dart';
import '../widgets/movement_method_selector.dart';
import '../widgets/real_time_statistics_indicator.dart';
import '../services/activity_tracker_service.dart';

class NewActivityScreen extends StatefulWidget {
  const NewActivityScreen({super.key});

  @override
  State<NewActivityScreen> createState() => _NewActivityScreenState();
}

class _NewActivityScreenState extends State<NewActivityScreen> {
  // State variables for movement method
  String? _selectedMethod; // Selected movement method
  Color? _selectedColor; // Color for selected method
  bool _isMethodSelected = false; // Check if method is selected
  bool _isTracking = false; // Check if tracking is active
  bool _isPaused = false; // Check if activity is paused

  // State variables for statistics
  double _currentDistance = 0.0;
  double _currentSpeed = 0.0;
  String _currentDuration = '0 mins';
  double _currentCarbonReduced = 0.0;

  // Services
  final ActivityTrackerService _tracker = ActivityTrackerService();

  // Map controller and style
  GoogleMapController? _mapController;
  String? _mapStyle; // Map style JSON string
  late bool isNightMode; // To determine whether it's night mode

  @override
  void initState() {
    super.initState();
    _checkTimeForTheme(); // Check whether it's night mode
    _loadMapStyle(); // Load the appropriate map style
  }

  @override
  void dispose() {
    _tracker.stop();
    super.dispose();
  }

  // Check the current time to determine day or night mode
  void _checkTimeForTheme() {
    final now = DateTime.now();
    final hour = now.hour;

    setState(() {
      isNightMode = hour >= 18 || hour < 6; // Night mode: 6 PM to 6 AM
    });
  }

  // Load the appropriate map style based on the current mode
  Future<void> _loadMapStyle() async {
    if (isNightMode) {
      final darkMapStyle = await DefaultAssetBundle.of(context)
          .loadString('assets/map_styles/dark_map.json');

      setState(() {
        _mapStyle = darkMapStyle;
      });
    } else {
      setState(() {
        _mapStyle = null;
      });
    }
  }

  // Start tracking
  void _startTracking() {
    setState(() {
      _isTracking = true;
      _isPaused = false;
    });
    _tracker.start(_selectedMethod!);

    // Listen to real-time updates from the tracker
    _tracker.statsStream.listen((stats) {
      setState(() {
        _currentDistance = stats['distance'] as double;
        _currentSpeed = stats['speed'] as double;
        _currentDuration = _formatDuration(stats['duration'] as Duration);
        _currentCarbonReduced = stats['carbonReduced'] as double;
      });
    });
  }

  // Pause tracking
  void _pauseTracking() {
    setState(() {
      _isPaused = true;
    });
    _tracker.pause();
  }

  // Resume tracking
  void _resumeTracking() {
    setState(() {
      _isPaused = false;
    });
    _tracker.resume();
  }

  // Stop tracking and reset
  void _stopTracking() {
    _tracker.stop();
    setState(() {
      _isTracking = false;
      _isPaused = false;
      _currentDistance = 0.0;
      _currentSpeed = 0.0;
      _currentDuration = '0 mins';
      _currentCarbonReduced = 0.0;
    });
    _tracker.stop();
  }

  // Format duration for display
  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')} mins';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          'New Activity',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.close, color: Colors.red),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Google Maps Widget
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: LatLng(-7.7829, 110.3671), // Default location (Jogja)
                  zoom: _isTracking ? 16 : 14, // Zoom in when tracking
                ),
                myLocationEnabled: true, // Show device location
                myLocationButtonEnabled: true, // Show location button
                polylines: {
                  Polyline(
                    polylineId: const PolylineId('route'),
                    points: _tracker.getRoute(), // Highlight real-time route
                    color: _selectedColor ?? Colors.green,
                    width: 5,
                  ),
                },
                onMapCreated: (GoogleMapController controller) {
                  _mapController = controller;
                  if (_mapStyle != null) {
                    _mapController!.setMapStyle(_mapStyle);
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Movement Method Selector
          if (!_isTracking)
            MovementMethodSelector(
              isTracking: _isTracking,
              onMethodSelected: (String method, Color color) {
                setState(() {
                  _selectedMethod = method;
                  _selectedColor = color;
                  _isMethodSelected = true; // Enable Start Activity button
                });
              },
            )
          else
            RealTimeStatisticsIndicator(speed: _currentSpeed),
          const SizedBox(height: 16),
          // Activity Statistics
          ActivityStatistics(
            distance: _currentDistance,
            duration: _currentDuration,
            carbonReduced: _currentCarbonReduced, // Perbarui parameter
          ),
          const SizedBox(height: 16),
          // Start/Pause/Finish Buttons
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (!_isTracking) // Saat belum memulai aktivitas
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isMethodSelected ? _selectedColor : Colors.transparent,
                        side: BorderSide(
                          color: _isMethodSelected
                              ? _selectedColor!
                              : Colors.grey, // Outline jika belum memilih metode
                          width: 2,
                        ),
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      onPressed: _isMethodSelected ? _startTracking : null,
                      icon: Icon(
                        Icons.play_arrow,
                        color: _isMethodSelected ? Colors.white : Colors.grey,
                      ),
                      label: Text(
                        'Start Activity',
                        style: TextStyle(
                          color: _isMethodSelected ? Colors.white : Colors.grey,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  )
                else if (_isPaused) // Saat aktivitas dijeda
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              minimumSize: const Size(100, 50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                            onPressed: _resumeTracking, // Lanjutkan aktivitas
                            icon: const Icon(Icons.play_arrow, color: Colors.white),
                            label: const Text(
                              'Resume',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8), // Jarak antar tombol
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              minimumSize: const Size(100, 50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                            onPressed: _stopTracking, // Hentikan aktivitas
                            icon: const Icon(Icons.stop, color: Colors.white),
                            label: const Text(
                              'Finish',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else // Saat aktivitas sedang berjalan
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      onPressed: _pauseTracking, // Jeda aktivitas
                      icon: const Icon(Icons.pause, color: Colors.white),
                      label: const Text(
                        'Pause',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 25),
        ],
      ),
    );
  }
}
