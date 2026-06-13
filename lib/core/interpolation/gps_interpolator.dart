import 'package:gotrack_cam/core/gps/gps_point.dart';

/// Provides GPS data for specific timestamps using linear interpolation.
class GpsInterpolator {
  /// Returns the interpolated GPS point for a given frame timestamp.
  /// Uses binary search to find bracketing points, then linear interpolation.
  static GpsPoint? getGpsForFrame(
    DateTime timestamp,
    List<GpsPoint> points,
  ) {
    if (points.isEmpty) return null;
    if (points.length == 1) return points.first;

    final targetMs = timestamp.millisecondsSinceEpoch;

    // Before first point
    if (targetMs <= points.first.timestamp.millisecondsSinceEpoch) {
      return points.first;
    }

    // After last point
    if (targetMs >= points.last.timestamp.millisecondsSinceEpoch) {
      return points.last;
    }

    // Binary search for bracketing interval
    int low = 0;
    int high = points.length - 1;

    while (low < high - 1) {
      final mid = (low + high) ~/ 2;
      if (points[mid].timestamp.millisecondsSinceEpoch <= targetMs) {
        low = mid;
      } else {
        high = mid;
      }
    }

    final a = points[low];
    final b = points[high];
    final aMs = a.timestamp.millisecondsSinceEpoch;
    final bMs = b.timestamp.millisecondsSinceEpoch;

    if (bMs == aMs) return a;

    final t = (targetMs - aMs) / (bMs - aMs);
    return GpsPoint.lerp(a, b, t);
  }
}
