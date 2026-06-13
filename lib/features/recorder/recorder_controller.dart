import 'package:flutter/foundation.dart';

import 'package:gotrack_cam/core/camera/camera_service.dart';
import 'package:gotrack_cam/core/gps/gps_service.dart';
import 'package:gotrack_cam/core/fusion/sync_controller.dart';

class RecorderController {
  RecorderController(this.cameraService, this.gpsService);

  final CameraService cameraService;
  final GpsService gpsService;
  final SyncController _syncController = SyncController();

  final ValueNotifier<bool> isSessionActive = ValueNotifier<bool>(false);

  SessionData? lastSession;

  Future<void> startSession() async {
    gpsService.clearSession();
    final videoPath = await cameraService.startRecording();
    final now = DateTime.now().toUtc();
    _syncController.startSession(videoPath, now);
    gpsService.startTracking();
    isSessionActive.value = true;
  }

  Future<SessionData?> stopSession() async {
    await cameraService.stopRecording();
    gpsService.stopTracking();
    final now = DateTime.now().toUtc();
    final session = _syncController.stopSession(gpsService.sessionPoints, now);
    lastSession = session;
    isSessionActive.value = false;
    return session;
  }

  void dispose() {
    isSessionActive.dispose();
  }
}
