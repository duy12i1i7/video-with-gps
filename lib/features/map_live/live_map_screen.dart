import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'package:gotrack_cam/core/gps/gps_service.dart';
import 'package:gotrack_cam/features/map_live/live_map_controller.dart';
import 'package:gotrack_cam/ui/theme/app_theme.dart';

const _darkMapStyle = '''
[
  {"elementType":"geometry","stylers":[{"color":"#212121"}]},
  {"elementType":"labels.icon","stylers":[{"visibility":"off"}]},
  {"elementType":"labels.text.fill","stylers":[{"color":"#757575"}]},
  {"elementType":"labels.text.stroke","stylers":[{"color":"#212121"}]},
  {"featureType":"administrative","elementType":"geometry","stylers":[{"color":"#757575"}]},
  {"featureType":"administrative.country","elementType":"labels.text.fill","stylers":[{"color":"#9e9e9e"}]},
  {"featureType":"administrative.land_parcel","stylers":[{"visibility":"off"}]},
  {"featureType":"administrative.locality","elementType":"labels.text.fill","stylers":[{"color":"#bdbdbd"}]},
  {"featureType":"poi","elementType":"labels.text.fill","stylers":[{"color":"#757575"}]},
  {"featureType":"poi.park","elementType":"geometry","stylers":[{"color":"#181818"}]},
  {"featureType":"poi.park","elementType":"labels.text.fill","stylers":[{"color":"#616161"}]},
  {"featureType":"poi.park","elementType":"labels.text.stroke","stylers":[{"color":"#1b1b1b"}]},
  {"featureType":"road","elementType":"geometry.fill","stylers":[{"color":"#2c2c2c"}]},
  {"featureType":"road","elementType":"labels.text.fill","stylers":[{"color":"#8a8a8a"}]},
  {"featureType":"road.arterial","elementType":"geometry","stylers":[{"color":"#373737"}]},
  {"featureType":"road.highway","elementType":"geometry","stylers":[{"color":"#3c3c3c"}]},
  {"featureType":"road.highway.controlled_access","elementType":"geometry","stylers":[{"color":"#4e4e4e"}]},
  {"featureType":"road.local","elementType":"labels.text.fill","stylers":[{"color":"#616161"}]},
  {"featureType":"transit","elementType":"labels.text.fill","stylers":[{"color":"#757575"}]},
  {"featureType":"water","elementType":"geometry","stylers":[{"color":"#000000"}]},
  {"featureType":"water","elementType":"labels.text.fill","stylers":[{"color":"#3d3d3d"}]}
]
''';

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
  GoogleMapController? _mapController;
  bool _autoFollow = true;

  @override
  void initState() {
    super.initState();
    _controller = LiveMapController(gpsService: widget.gpsService);
    _controller.start();
    _controller.cameraPosition.addListener(_onCameraUpdate);
  }

  @override
  void dispose() {
    _controller.cameraPosition.removeListener(_onCameraUpdate);
    _controller.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  void _onCameraUpdate() {
    if (!_autoFollow) return;
    final pos = _controller.cameraPosition.value;
    if (pos != null && _mapController != null) {
      _mapController!.animateCamera(CameraUpdate.newCameraPosition(pos));
    }
  }

  CameraPosition get _initialPosition {
    final current = widget.gpsService.currentPoint.value;
    if (current != null) {
      return CameraPosition(
        target: LatLng(current.latitude, current.longitude),
        zoom: 15,
      );
    }
    return const CameraPosition(target: LatLng(0, 0), zoom: 15);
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
      body: ValueListenableBuilder<Set<Polyline>>(
        valueListenable: _controller.polylines,
        builder: (context, polylines, _) {
          return ValueListenableBuilder<Set<Marker>>(
            valueListenable: _controller.markers,
            builder: (context, markers, _) {
              return GoogleMap(
                mapType: MapType.normal,
                style: _darkMapStyle,
                initialCameraPosition: _initialPosition,
                myLocationEnabled: false,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                polylines: polylines,
                markers: markers,
                onMapCreated: (controller) {
                  _mapController = controller;
                },
              );
            },
          );
        },
      ),
    );
  }
}
