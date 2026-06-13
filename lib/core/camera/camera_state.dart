enum RecordingStatus { idle, recording, paused }

class CameraState {
  final RecordingStatus status;
  final String? filePath;
  final DateTime? startTime;
  final Duration elapsed;

  const CameraState({
    this.status = RecordingStatus.idle,
    this.filePath,
    this.startTime,
    this.elapsed = Duration.zero,
  });

  CameraState copyWith({
    RecordingStatus? status,
    String? filePath,
    DateTime? startTime,
    Duration? elapsed,
  }) {
    return CameraState(
      status: status ?? this.status,
      filePath: filePath ?? this.filePath,
      startTime: startTime ?? this.startTime,
      elapsed: elapsed ?? this.elapsed,
    );
  }

  bool get isRecording => status == RecordingStatus.recording;
}
