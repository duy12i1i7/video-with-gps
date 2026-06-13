import 'dart:async';

import 'package:flutter/material.dart';
import 'package:camera/camera.dart';

import 'package:gotrack_cam/core/camera/camera_service.dart';
import 'package:gotrack_cam/core/camera/camera_state.dart';
import 'package:gotrack_cam/core/gps/gps_point.dart';
import 'package:gotrack_cam/core/gps/gps_service.dart';
import 'package:gotrack_cam/features/recorder/recorder_controller.dart';
import 'package:gotrack_cam/ui/hud/hud_overlay.dart';
import 'package:gotrack_cam/ui/theme/app_theme.dart';

class RecorderScreen extends StatefulWidget {
  const RecorderScreen({
    super.key,
    required this.cameraService,
    required this.gpsService,
    required this.recorderController,
  });

  final CameraService cameraService;
  final GpsService gpsService;
  final RecorderController recorderController;

  @override
  State<RecorderScreen> createState() => _RecorderScreenState();
}

class _RecorderScreenState extends State<RecorderScreen>
    with SingleTickerProviderStateMixin {
  bool _isCameraReady = false;
  late final AnimationController _pulseController;
  Timer? _elapsedTimer;
  Duration _elapsed = Duration.zero;

  CameraService get _camera => widget.cameraService;
  GpsService get _gps => widget.gpsService;
  RecorderController get _recorder => widget.recorderController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      if (_camera.controller == null) {
        await _camera.initialize();
      }
      if (mounted) {
        setState(() => _isCameraReady = _camera.controller?.value.isInitialized ?? false);
      }
    } catch (e) {
      debugPrint('Camera init error: $e');
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _elapsedTimer?.cancel();
    super.dispose();
  }

  void _startElapsedTimer() {
    _elapsed = Duration.zero;
    _elapsedTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _elapsed += const Duration(seconds: 1));
      }
    });
  }

  void _stopElapsedTimer() {
    _elapsedTimer?.cancel();
    _elapsedTimer = null;
  }

  Future<void> _toggleRecording() async {
    final state = _camera.stateNotifier.value;
    if (state.status == RecordingStatus.recording) {
      _pulseController.stop();
      _pulseController.reset();
      _stopElapsedTimer();
      await _recorder.stopSession();
    } else {
      _pulseController.repeat(reverse: true);
      _startElapsedTimer();
      await _recorder.startSession();
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (!_isCameraReady || _camera.controller == null) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: AppTheme.secondary),
              SizedBox(height: 16),
              Text(
                'Initializing camera...',
                style: TextStyle(
                  fontFamily: AppTheme.monoFontFamily,
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Camera preview
          CameraPreview(_camera.controller!),

          // HUD overlay at top
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ValueListenableBuilder<CameraState>(
              valueListenable: _camera.stateNotifier,
              builder: (context, cameraState, _) {
                return ValueListenableBuilder<GpsPoint?>(
                  valueListenable: _gps.currentPoint,
                  builder: (context, gpsPoint, _) {
                    return HudOverlay(
                      gpsPoint: gpsPoint,
                      isRecording: cameraState.isRecording,
                      elapsed: _elapsed,
                      gpsActive: gpsPoint != null,
                    );
                  },
                );
              },
            ),
          ),

          // Bottom bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildBottomBar(),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        bottom: MediaQuery.of(context).padding.bottom + 16,
        top: 16,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [Colors.black87, Colors.transparent],
        ),
      ),
      child: ValueListenableBuilder<CameraState>(
        valueListenable: _camera.stateNotifier,
        builder: (context, cameraState, _) {
          final isRecording = cameraState.status == RecordingStatus.recording;

          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Map button
              _ActionButton(
                icon: Icons.map_outlined,
                label: 'Map',
                onPressed: () {},
              ),

              // Record button
              _RecordButton(
                isRecording: isRecording,
                pulseAnimation: _pulseController,
                onPressed: _toggleRecording,
              ),

              // Export button
              _ActionButton(
                icon: Icons.file_download_outlined,
                label: 'Export',
                onPressed: _recorder.lastSession != null ? () {} : null,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RecordButton extends StatelessWidget {
  const _RecordButton({
    required this.isRecording,
    required this.pulseAnimation,
    required this.onPressed,
  });

  final bool isRecording;
  final AnimationController pulseAnimation;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: AnimatedBuilder(
        animation: pulseAnimation,
        builder: (context, child) {
          final scale = isRecording ? 1.0 + pulseAnimation.value * 0.1 : 1.0;
          return Transform.scale(
            scale: scale,
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white,
                  width: 4,
                ),
                color: isRecording ? AppTheme.recording : Colors.transparent,
                boxShadow: isRecording
                    ? [
                        BoxShadow(
                          color: AppTheme.recording.withValues(alpha: 0.4),
                          blurRadius: 16,
                          spreadRadius: 2,
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: isRecording
                    ? const Icon(Icons.stop, color: Colors.white, size: 32)
                    : Container(
                        width: 28,
                        height: 28,
                        decoration: const BoxDecoration(
                          color: AppTheme.recording,
                          shape: BoxShape.circle,
                        ),
                      ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final color = enabled ? Colors.white : Colors.white38;

    return GestureDetector(
      onTap: onPressed,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontFamily: AppTheme.monoFontFamily,
              color: color,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

/// Lightweight animated builder to avoid name clash with Flutter's AnimatedBuilder.
class AnimatedBuilder extends AnimatedWidget {
  const AnimatedBuilder({
    super.key,
    required Animation<double> animation,
    required this.builder,
  }) : super(listenable: animation);

  final Widget Function(BuildContext context, Widget? child) builder;

  @override
  Widget build(BuildContext context) => builder(context, null);
}
