import 'dart:async';

import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import 'package:gotrack_cam/core/gps/gps_point.dart';
import 'package:gotrack_cam/core/gps/gps_service.dart';

class LiveMapController {
  LiveMapController({required this.gpsService});

  final GpsService gpsService;

  final ValueNotifier<List<LatLng>> trackPoints = ValueNotifier<List<LatLng>>([]);
  final ValueNotifier<LatLng?> currentPosition = ValueNotifier<LatLng?>(null);

  StreamSubscription<GpsPoint>? _subscription;

  void start() {
    _subscription = gpsService.pointStream.listen(_onGpsPoint);
  }

  void _onGpsPoint(GpsPoint point) {
    final latLng = LatLng(point.latitude, point.longitude);
    
    // Update track points list
    trackPoints.value = [...trackPoints.value, latLng];
    
    // Update current position
    currentPosition.value = latLng;
  }

  void stop() {
    _subscription?.cancel();
    _subscription = null;
  }

  void dispose() {
    stop();
    trackPoints.dispose();
    currentPosition.dispose();
  }
}
