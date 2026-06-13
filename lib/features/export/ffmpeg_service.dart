import 'dart:math';

import 'package:ffmpeg_kit_flutter/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter/return_code.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import 'package:gotrack_cam/core/gps/gps_point.dart';

class FfmpegService {
  /// Embeds GPS metadata into an MP4 video file.
  Future<String?> embedGpsMetadata({
    required String videoPath,
    required List<GpsPoint> points,
    required String outputDir,
  }) async {
    if (points.isEmpty) return null;

    final first = points.first;
    final last = points.last;
    final totalDistance = _calculateTotalDistance(points);
    final duration = last.timestamp.difference(first.timestamp);

    final comment = 'GoTrack GPS Log | '
        'Points: ${points.length} | '
        'Distance: ${totalDistance.toStringAsFixed(1)}m | '
        'Duration: ${duration.inSeconds}s | '
        'Start: ${first.latitude.toStringAsFixed(6)},${first.longitude.toStringAsFixed(6)} | '
        'End: ${last.latitude.toStringAsFixed(6)},${last.longitude.toStringAsFixed(6)}';

    // ISO 6709 location format: +DD.DDDD+DDD.DDDD/
    final location =
        '${_formatIso6709(first.latitude)}${_formatIso6709(first.longitude)}/';

    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final outputPath = '$outputDir/gotrack_meta_$timestamp.mp4';

    final command = '-i "$videoPath" '
        '-metadata comment="$comment" '
        '-metadata location="$location" '
        '-metadata creation_time="${first.timestamp.toUtc().toIso8601String()}" '
        '-c copy '
        '"$outputPath"';

    debugPrint('FFmpeg command: $command');

    try {
      final session = await FFmpegKit.execute(command);
      final returnCode = await session.getReturnCode();

      if (ReturnCode.isSuccess(returnCode)) {
        debugPrint('FFmpeg metadata embedding succeeded: $outputPath');
        return outputPath;
      } else {
        final logs = await session.getAllLogsAsString();
        debugPrint('FFmpeg metadata embedding failed: $logs');
        return null;
      }
    } catch (e) {
      debugPrint('FFmpeg error: $e');
      return null;
    }
  }

  /// Re-encodes video with H.264/AAC codecs.
  Future<String?> exportProcessedVideo({
    required String videoPath,
    required String outputDir,
  }) async {
    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final outputPath = '$outputDir/gotrack_processed_$timestamp.mp4';

    final command = '-i "$videoPath" '
        '-c:v libx264 -preset fast '
        '-c:a aac '
        '-y "$outputPath"';

    debugPrint('FFmpeg re-encode command: $command');

    try {
      final session = await FFmpegKit.execute(command);
      final returnCode = await session.getReturnCode();

      if (ReturnCode.isSuccess(returnCode)) {
        debugPrint('FFmpeg re-encode succeeded: $outputPath');
        return outputPath;
      } else {
        final logs = await session.getAllLogsAsString();
        debugPrint('FFmpeg re-encode failed: $logs');
        return null;
      }
    } catch (e) {
      debugPrint('FFmpeg error: $e');
      return null;
    }
  }

  double _calculateTotalDistance(List<GpsPoint> points) {
    double total = 0;
    for (int i = 1; i < points.length; i++) {
      total += _haversineDistance(points[i - 1], points[i]);
    }
    return total;
  }

  /// Haversine formula for distance between two GPS points (meters).
  double _haversineDistance(GpsPoint a, GpsPoint b) {
    const earthRadius = 6371000.0; // meters
    final dLat = _toRadians(b.latitude - a.latitude);
    final dLon = _toRadians(b.longitude - a.longitude);
    final aLat = _toRadians(a.latitude);
    final bLat = _toRadians(b.latitude);

    final x =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(aLat) * cos(bLat) * sin(dLon / 2) * sin(dLon / 2);
    final c = 2 * atan2(sqrt(x), sqrt(1 - x));
    return earthRadius * c;
  }

  double _toRadians(double degrees) => degrees * pi / 180;

  String _formatIso6709(double coord) {
    return coord >= 0
        ? '+${coord.toStringAsFixed(4)}'
        : coord.toStringAsFixed(4);
  }
}
