import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:gotrack_cam/core/gps/gps_service.dart';
import 'package:gotrack_cam/features/map_live/live_map_controller.dart';
import 'package:gotrack_cam/ui/theme/app_theme.dart';

class LiveMapScreen extends StatefulWidget {
  const LiveMapScreen({
    super.key,
    required this.gpsService,
  });

  final GpsService gpsService;

  @override
  State<LiveMapScreen> createState() => _LiveMapScreenState();
}

class _LiveMapScreenState extends State<LiveMapScreen> {
  late final LiveMapController _controller;
  final MapController _mapController = MapController();
  bool _autoFollow = true;

  @override
  void initState() {
    super.initState();
    _controller = LiveMapController(gpsService: widget.gpsService);
    _controller.start();
    _controller.currentPosition.addListener(_onCameraUpdate);
  }

  @override
  void dispose() {
    _controller.currentPosition.removeListener(_onCameraUpdate);
    _controller.dispose();
    _mapController.dispose();
    super.dispose();
  }

  void _onCameraUpdate() {
    if (!_autoFollow) return;
    final pos = _controller.currentPosition.value;
    if (pos != null) {
      _mapController.move(pos, 17.0);
    }
  }

  LatLng get _initialPosition {
    final current = widget.gpsService.currentPoint.value;
    if (current != null) {
      return LatLng(current.latitude, current.longitude);
    }
    return const LatLng(0, 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Live Map'),
        backgroundColor: AppTheme.surface,
        actions: [
          IconButton(
            icon: Icon(
              _autoFollow ? Icons.gps_fixed : Icons.gps_not_fixed,
              color: _autoFollow ? AppTheme.secondary : AppTheme.textSecondary,
            ),
            tooltip: _autoFollow ? 'Auto-follow on' : 'Auto-follow off',
            onPressed: () {
              setState(() => _autoFollow = !_autoFollow);
              if (_autoFollow) _onCameraUpdate();
            },
          ),
        ],
      ),
      body: FlutterMap(
        mapController: _mapController,
        options: MapOptions(
          initialCenter: _initialPosition,
          initialZoom: 15.0,
        ),
        children: [
          // Dark Mode Tile Layer filter
          ColorFiltered(
            colorFilter: const ColorFilter.matrix([
              -1,  0,  0, 0, 255,
               0, -1,  0, 0, 255,
               0,  0, -1, 0, 255,
               0,  0,  0, 1,   0,
            ]),
            child: TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.gotrack.gotrack_cam',
            ),
          ),
          // Polylines
          ValueListenableBuilder<List<LatLng>>(
            valueListenable: _controller.trackPoints,
            builder: (context, points, _) {
              return PolylineLayer(
                polylines: [
                  Polyline(
                    points: points,
                    color: AppTheme.secondary,
                    strokeWidth: 4.0,
                  ),
                ],
              );
            },
          ),
          // Markers
          ValueListenableBuilder<LatLng?>(
            valueListenable: _controller.currentPosition,
            builder: (context, position, _) {
              if (position == null) return const SizedBox.shrink();
              return MarkerLayer(
                markers: [
                  Marker(
                    point: position,
                    width: 40,
                    height: 40,
                    child: const Icon(
                      Icons.navigation,
                      color: AppTheme.primary,
                      size: 30,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
