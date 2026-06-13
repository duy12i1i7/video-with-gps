import 'dart:async';

import 'package:flutter/material.dart';
import 'package:gotrack_cam/core/gps/gps_point.dart';
import 'package:gotrack_cam/ui/theme/app_theme.dart';

class HudOverlay extends StatefulWidget {
  const HudOverlay({
    super.key,
    required this.gpsPoint,
    required this.isRecording,
    required this.elapsed,
    required this.gpsActive,
  });

  final GpsPoint? gpsPoint;
  final bool isRecording;
  final Duration elapsed;
  final bool gpsActive;

  @override
  State<HudOverlay> createState() => _HudOverlayState();
}

class _HudOverlayState extends State<HudOverlay> {
  Timer? _blinkTimer;
  bool _recVisible = true;

  @override
  void initState() {
    super.initState();
    _startBlinkIfNeeded();
  }

  @override
  void didUpdateWidget(covariant HudOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isRecording != oldWidget.isRecording) {
      _startBlinkIfNeeded();
    }
  }

  void _startBlinkIfNeeded() {
    _blinkTimer?.cancel();
    if (widget.isRecording) {
      _blinkTimer = Timer.periodic(const Duration(milliseconds: 600), (_) {
        if (mounted) {
          setState(() => _recVisible = !_recVisible);
        }
      });
    } else {
      _recVisible = true;
    }
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    super.dispose();
  }

  String _formatElapsed(Duration d) {
    final hours = d.inHours.toString().padLeft(2, '0');
    final minutes = (d.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  String _formatCoord(double? value, int decimals) {
    if (value == null) return '--';
    return value.toStringAsFixed(decimals);
  }

  @override
  Widget build(BuildContext context) {
    final point = widget.gpsPoint;

    return SafeArea(
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          color: AppTheme.hudBackground,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(12)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top row: REC indicator + GPS status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildRecIndicator(),
                _buildGpsStatus(),
              ],
            ),
            const SizedBox(height: 6),

            // Middle row: Lat / Lon
            Row(
              children: [
                Expanded(
                  child: Text(
                    'LAT ${_formatCoord(point?.latitude, 6)}',
                    style: _monoStyle(12),
                  ),
                ),
                Expanded(
                  child: Text(
                    'LON ${_formatCoord(point?.longitude, 6)}',
                    style: _monoStyle(12),
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),

            // Bottom row: Speed, Accuracy, Altitude
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildMetric(
                  'SPD',
                  point?.speed != null
                      ? '${point!.speed.toStringAsFixed(1)} m/s'
                      : '-- m/s',
                ),
                _buildMetric(
                  'ACC',
                  point?.accuracy != null
                      ? '${point!.accuracy.toStringAsFixed(1)} m'
                      : '-- m',
                ),
                _buildMetric(
                  'ALT',
                  point?.altitude != null
                      ? '${point!.altitude.toStringAsFixed(0)} m'
                      : '-- m',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecIndicator() {
    if (!widget.isRecording) {
      return Text(
        'STANDBY',
        style: _monoStyle(13, color: AppTheme.textSecondary),
      );
    }

    return AnimatedOpacity(
      opacity: _recVisible ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 200),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(
              color: AppTheme.recording,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            'REC',
            style: _monoStyle(13, color: AppTheme.recording),
          ),
          const SizedBox(width: 8),
          Text(
            _formatElapsed(widget.elapsed),
            style: _monoStyle(13, color: AppTheme.recording),
          ),
        ],
      ),
    );
  }

  Widget _buildGpsStatus() {
    final active = widget.gpsActive;
    final color = active ? AppTheme.primary : AppTheme.recording;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 5),
        Icon(Icons.satellite_alt, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          active ? 'GPS' : 'NO GPS',
          style: _monoStyle(11, color: color),
        ),
      ],
    );
  }

  Widget _buildMetric(String label, String value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: _monoStyle(9, color: AppTheme.textSecondary)),
        const SizedBox(height: 2),
        Text(value, style: _monoStyle(12)),
      ],
    );
  }

  TextStyle _monoStyle(double size, {Color color = AppTheme.primary}) {
    return TextStyle(
      fontFamily: AppTheme.monoFontFamily,
      fontSize: size,
      fontWeight: FontWeight.w500,
      color: color,
      letterSpacing: 0.5,
    );
  }
}
