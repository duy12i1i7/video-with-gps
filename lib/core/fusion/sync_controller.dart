import 'package:gotrack_cam/core/gps/gps_point.dart';
import 'package:gotrack_cam/core/interpolation/gps_interpolator.dart';

class SessionData {
  final String videoPath;
  final List<GpsPoint> gpsPoints;
  final DateTime startTime;
  final DateTime endTime;

  const SessionData({
    required this.videoPath,
    required this.gpsPoints,
    required this.startTime,
    required this.endTime,
  });

  Duration get duration => endTime.difference(startTime);

  Map<String, dynamic> toJson() => {
    'videoPath': videoPath,
    'gpsPoints': gpsPoints.map((p) => p.toJson()).toList(),
    'startTime': startTime.toIso8601String(),
    'endTime': endTime.toIso8601String(),
  };
}

class SyncController {
  DateTime? _sessionStart;
  String? _videoPath;
  List<GpsPoint> _gpsLog = [];

  void startSession(String videoPath, DateTime startTime) {
    _videoPath = videoPath;
    _sessionStart = startTime;
    _gpsLog = [];
  }

  SessionData stopSession(List<GpsPoint> points, DateTime endTime) {
    _gpsLog = List.of(points);

    return SessionData(
      videoPath: _videoPath ?? '',
      gpsPoints: _gpsLog,
      startTime: _sessionStart ?? endTime,
      endTime: endTime,
    );
  }

  GpsPoint? getGpsForFrame(DateTime frameTimestamp) {
    return GpsInterpolator.getGpsForFrame(frameTimestamp, _gpsLog);
  }
}
