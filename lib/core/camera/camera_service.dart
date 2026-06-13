import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';

import 'package:gotrack_cam/core/camera/camera_state.dart';

class CameraService {
  CameraService([this._cameras]);

  List<CameraDescription>? _cameras;
  CameraController? _controller;
  final ValueNotifier<CameraState> stateNotifier =
      ValueNotifier(const CameraState());

  CameraController? get controller => _controller;

  Future<void> initialize() async {
    try {
      _cameras ??= await availableCameras();
      if (_cameras == null || _cameras!.isEmpty) {
        throw CameraException('noCameras', 'No cameras available on device');
      }

      final backCamera = _cameras!.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => _cameras!.first,
      );

      _controller = CameraController(
        backCamera,
        ResolutionPreset.high,
        enableAudio: true,
      );

      await _controller!.initialize();
    } on CameraException catch (e) {
      debugPrint('CameraService.initialize error: ${e.code} - ${e.description}');
      rethrow;
    }
  }

  Future<String> startRecording() async {
    try {
      if (_controller == null || !_controller!.value.isInitialized) {
        throw CameraException(
          'notInitialized',
          'Camera controller is not initialized',
        );
      }

      final tempDir = await getTemporaryDirectory();
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final filePath = '${tempDir.path}/gotrack_$timestamp.mp4';

      await _controller!.startVideoRecording();

      final now = DateTime.now();
      stateNotifier.value = stateNotifier.value.copyWith(
        status: RecordingStatus.recording,
        filePath: filePath,
        startTime: now,
        elapsed: Duration.zero,
      );

      return filePath;
    } on CameraException catch (e) {
      debugPrint('CameraService.startRecording error: ${e.code} - ${e.description}');
      rethrow;
    }
  }

  Future<String> stopRecording() async {
    try {
      if (_controller == null || !_controller!.value.isRecordingVideo) {
        throw CameraException(
          'notRecording',
          'Camera is not currently recording',
        );
      }

      final xFile = await _controller!.stopVideoRecording();

      stateNotifier.value = stateNotifier.value.copyWith(
        status: RecordingStatus.idle,
      );

      return xFile.path;
    } on CameraException catch (e) {
      debugPrint('CameraService.stopRecording error: ${e.code} - ${e.description}');
      rethrow;
    }
  }

  void dispose() {
    _controller?.dispose();
    _controller = null;
    stateNotifier.dispose();
  }
}
