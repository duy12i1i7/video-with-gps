import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:gotrack_cam/core/gps/gps_point.dart';
import 'package:gotrack_cam/core/gps/kalman_filter.dart';

class GpsService {
  final KalmanFilter1D _latFilter = KalmanFilter1D();
  final KalmanFilter1D _lonFilter = KalmanFilter1D();

  final StreamController<GpsPoint> _pointController =
      StreamController<GpsPoint>.broadcast();
  StreamSubscription<Position>? _positionSubscription;

  final ValueNotifier<GpsPoint?> currentPoint = ValueNotifier(null);
  final List<GpsPoint> _sessionPoints = [];

  Stream<GpsPoint> get pointStream => _pointController.stream;

  List<GpsPoint> get sessionPoints => List.unmodifiable(_sessionPoints);

  Future<bool> requestPermissions() async {
    final status = await Permission.locationWhenInUse.request();
    return status.isGranted;
  }

  Future<bool> checkPermissions() async {
    final status = await Permission.locationWhenInUse.status;
    return status.isGranted;
  }

  void startTracking() {
    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 1,
    );

    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen(
      _onPositionUpdate,
      onError: (Object error) {
        debugPrint('GpsService position stream error: $error');
      },
    );
  }

  void stopTracking() {
    _positionSubscription?.cancel();
    _positionSubscription = null;
  }

  void _onPositionUpdate(Position position) {
    final filteredLat = _latFilter.filter(position.latitude);
    final filteredLon = _lonFilter.filter(position.longitude);

    final point = GpsPoint(
      latitude: filteredLat,
      longitude: filteredLon,
      accuracy: position.accuracy,
      speed: position.speed,
      altitude: position.altitude,
      timestamp: position.timestamp,
    );

    _sessionPoints.add(point);
    currentPoint.value = point;
    _pointController.add(point);
  }

  void clearSession() {
    _sessionPoints.clear();
    currentPoint.value = null;
    _latFilter.reset();
    _lonFilter.reset();
  }

  void dispose() {
    stopTracking();
    _pointController.close();
    currentPoint.dispose();
  }
}
