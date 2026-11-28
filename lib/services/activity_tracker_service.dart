import 'dart:async';
import 'package:flutter_application_1/services/firebase_service.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ActivityTrackerService {
  final List<Position> _positions = [];
  double totalDistance = 0.0;
  double carbonReduced = 0.0;
  String? selectedMethod;
  String? userId;  // Firebase User ID
  Timer? _timer;
  DateTime? _startTime;
  Duration _pausedDuration = Duration.zero;  // Track total paused time
  DateTime? _pauseStartTime;  // Track when pause started
  StreamSubscription<Position>? _locationSubscription;  // Handle location stream

  final StreamController<Map<String, dynamic>> _statsController =
      StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get statsStream => _statsController.stream;

  ActivityTrackerService() {
    setUserId();  // Initialize the userId when the service is created
  }

  void setUserId() {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      userId = user.uid;
      print("User ID set to: $userId");  // Debugging
    } else {
      print("No user logged in.");
      userId = null;
    }
  }

  void start(String method) {
    if (_timer != null && _timer!.isActive) {
      print("Error: Timer already running!");
      return;
    }

    selectedMethod = method;
    _positions.clear();
    totalDistance = 0.0;
    carbonReduced = 0.0;
    _startTime = DateTime.now();
    _pausedDuration = Duration.zero;
    _pauseStartTime = null;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final currentDuration = _calculateCurrentDuration();
      final speed = totalDistance > 0
          ? (totalDistance / 1000) / (currentDuration.inSeconds / 3600)
          : 0.0;

      carbonReduced = totalDistance * 0.15; // Calculate carbon reduced

      if (speed >= 0 && speed < 50) {
        _statsController.add({
          'distance': totalDistance / 1000,
          'duration': currentDuration,
          'speed': speed,
          'carbonReduced': carbonReduced,
        });
      }
    });

    _locationSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    ).listen((Position position) {
      if (_positions.isNotEmpty) {
        final lastPosition = _positions.last;

        final distance = Geolocator.distanceBetween(
          lastPosition.latitude,
          lastPosition.longitude,
          position.latitude,
          position.longitude,
        );

        if (distance > 5) {
          totalDistance += distance;
          _positions.add(position);
          print("DEBUG: Movement detected - Added distance=${distance.toStringAsFixed(2)}m, Total distance=${totalDistance.toStringAsFixed(2)}m");
        } else {
          print("DEBUG: Movement ignored - Distance=${distance.toStringAsFixed(2)}m is too small");
        }
      } else {
        _positions.add(position);
        print("DEBUG: First position added - Latitude=${position.latitude}, Longitude=${position.longitude}");
      }
    }, onError: (error) {
      print("Error in Geolocator stream: $error");
    });
  }

  void pause() {
    if (_timer != null && _timer!.isActive) {
      _timer!.cancel();
      _pauseStartTime = DateTime.now();
      print("Tracking paused");
    }
  }

  void resume() {
    if (_timer != null && _timer!.isActive) {
      print("Error: Timer is already active");
      return;
    }

    if (_startTime == null) {
      print("Error: No previous tracking session found");
      return;
    }

    if (_pauseStartTime != null) {
      _pausedDuration += DateTime.now().difference(_pauseStartTime!);
      _pauseStartTime = null;
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final currentDuration = _calculateCurrentDuration();
      final speed = totalDistance > 0
          ? (totalDistance / 1000) / (currentDuration.inSeconds / 3600)
          : 0.0;

      carbonReduced = totalDistance * 0.15;

      if (speed >= 0 && speed < 50) {
        _statsController.add({
          'distance': totalDistance / 1000,
          'duration': currentDuration,
          'speed': speed,
          'carbonReduced': carbonReduced,
        });
      }
    });
    print("Tracking resumed");
  }

  void stop() {
  if (_timer != null) {
    _timer!.cancel();
    _timer = null;
  }

  if (_locationSubscription != null) {
    _locationSubscription!.cancel();
    _locationSubscription = null;
  }

  Duration duration = Duration.zero;
  if (_startTime != null) {
    duration = _calculateCurrentDuration(); // Use the calculated duration that accounts for pauses
  }

  // Format duration as "mm:ss mins"
  String formattedDuration = "${duration.inMinutes}:${(duration.inSeconds % 60).toString().padLeft(2, '0')} mins";

  if (userId != null && selectedMethod != null) {
    FirebaseService firebaseService = FirebaseService();
    firebaseService.sendActivityData(
      userId: userId!,
      distance: totalDistance / 1000, // Convert meters to kilometers
      duration: formattedDuration,
      carbonReduced: carbonReduced,
      movementMethod: selectedMethod!,
    );
  } else {
    print("Error: No userId available for sending activity data.");
  }

  // Reset everything
  _positions.clear();
  totalDistance = 0.0;
  carbonReduced = 0.0;
  _startTime = null;
  selectedMethod = null;
  _pausedDuration = Duration.zero;
  _pauseStartTime = null;

  if (!_statsController.isClosed) {
    _statsController.add({
      'distance': 0.0,
      'duration': Duration.zero,
      'speed': 0.0,
      'carbonReduced': 0.0,
    });
  }
}

  Duration _calculateCurrentDuration() {
    if (_startTime == null) return Duration.zero;

    final now = DateTime.now();
    Duration totalDuration = now.difference(_startTime!);
    totalDuration -= _pausedDuration;

    if (_pauseStartTime != null) {
      totalDuration -= now.difference(_pauseStartTime!);
    }
    
    return totalDuration;
  }

  List<LatLng> getRoute() {
    return _positions.map((position) => LatLng(position.latitude, position.longitude)).toList();
  }
}
