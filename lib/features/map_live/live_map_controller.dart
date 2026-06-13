import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'package:gotrack_cam/core/gps/gps_point.dart';
import 'package:gotrack_cam/core/gps/gps_service.dart';

class LiveMapController {
  LiveMapController({required this.gpsService});

  final GpsService gpsService;

  final ValueNotifier<Set<Polyline>> polylines =
      ValueNotifier<Set<Polyline>>({});
  final ValueNotifier<Set<Marker>> markers = ValueNotifier<Set<Marker>>({});
  final ValueNotifier<CameraPosition?> cameraPosition =
      ValueNotifier<CameraPosition?>(null);

  final List<LatLng> _trackPoints = [];
  StreamSubscription<GpsPoint>? _subscription;

  static const _polylineId = PolylineId('live_track');
  static const _markerId = MarkerId('current_position');

  void start() {
    _subscription = gpsService.pointStream.listen(_onGpsPoint);
  }

  void _onGpsPoint(GpsPoint point) {
    final latLng = LatLng(point.latitude, point.longitude);
    _trackPoints.add(latLng);

    polylines.value = {
      Polyline(
        polylineId: _polylineId,
        points: List<LatLng>.from(_trackPoints),
        color: Colors.cyan,
        width: 4,
      ),
    };

    markers.value = {
      Marker(
        markerId: _markerId,
        position: latLng,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        infoWindow: InfoWindow(
          title: 'Current Position',
          snippet:
              '${point.latitude.toStringAsFixed(6)}, ${point.longitude.toStringAsFixed(6)}',
        ),
      ),
    };

    cameraPosition.value = CameraPosition(
      target: latLng,
      zoom: 17,
    );
  }

  void stop() {
    _subscription?.cancel();
    _subscription = null;
  }

  void dispose() {
    stop();
    polylines.dispose();
    markers.dispose();
    cameraPosition.dispose();
  }
}
