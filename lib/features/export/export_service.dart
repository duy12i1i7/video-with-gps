import 'dart:convert';
import 'dart:io';

import 'package:intl/intl.dart';

import 'package:gotrack_cam/core/gps/gps_point.dart';

class ExportService {
  String _generateFileName(String extension) {
    final now = DateTime.now();
    final formatter = DateFormat('yyyyMMdd_HHmmss');
    return 'gotrack_${formatter.format(now)}.$extension';
  }

  String _formatIso8601(DateTime dt) => dt.toUtc().toIso8601String();

  Future<String> exportJson(List<GpsPoint> points, String directory) async {
    final fileName = _generateFileName('json');
    final filePath = '$directory/$fileName';

    final data = points.map((p) => p.toJson()).toList();
    final jsonString = const JsonEncoder.withIndent('  ').convert(data);

    final file = File(filePath);
    await file.writeAsString(jsonString);
    return filePath;
  }

  Future<String> exportGpx(List<GpsPoint> points, String directory) async {
    final fileName = _generateFileName('gpx');
    final filePath = '$directory/$fileName';

    final buffer = StringBuffer()
      ..writeln('<?xml version="1.0" encoding="UTF-8"?>')
      ..writeln(
          '<gpx version="1.1" creator="GoTrack Cam" '
          'xmlns="http://www.topografix.com/GPX/1/1">')
      ..writeln('  <trk>')
      ..writeln('    <name>GoTrack Session</name>')
      ..writeln('    <trkseg>');

    for (final point in points) {
      buffer
        ..writeln(
            '      <trkpt lat="${point.latitude}" lon="${point.longitude}">')
        ..writeln('        <ele>${point.altitude}</ele>')
        ..writeln(
            '        <time>${_formatIso8601(point.timestamp)}</time>')
        ..writeln('        <speed>${point.speed}</speed>')
        ..writeln('      </trkpt>');
    }

    buffer
      ..writeln('    </trkseg>')
      ..writeln('  </trk>')
      ..writeln('</gpx>');

    final file = File(filePath);
    await file.writeAsString(buffer.toString());
    return filePath;
  }

  Future<String> exportKml(List<GpsPoint> points, String directory) async {
    final fileName = _generateFileName('kml');
    final filePath = '$directory/$fileName';

    final coordinates = points
        .map((p) => '${p.longitude},${p.latitude},${p.altitude}')
        .join(' ');

    final buffer = StringBuffer()
      ..writeln('<?xml version="1.0" encoding="UTF-8"?>')
      ..writeln('<kml xmlns="http://www.opengis.net/kml/2.2">')
      ..writeln('  <Document>')
      ..writeln('    <name>GoTrack Session</name>')
      ..writeln('    <Style id="trackStyle">')
      ..writeln('      <LineStyle>')
      ..writeln('        <color>ffff0000</color>')
      ..writeln('        <width>4</width>')
      ..writeln('      </LineStyle>')
      ..writeln('    </Style>')
      ..writeln('    <Placemark>')
      ..writeln('      <name>Track</name>')
      ..writeln('      <styleUrl>#trackStyle</styleUrl>')
      ..writeln('      <LineString>')
      ..writeln('        <coordinates>$coordinates</coordinates>')
      ..writeln('      </LineString>')
      ..writeln('    </Placemark>')
      ..writeln('  </Document>')
      ..writeln('</kml>');

    final file = File(filePath);
    await file.writeAsString(buffer.toString());
    return filePath;
  }
}
