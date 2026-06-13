class GpsPoint {
  final double latitude;
  final double longitude;
  final double accuracy;
  final double speed;
  final double altitude;
  final DateTime timestamp;

  const GpsPoint({
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    required this.speed,
    required this.altitude,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'latitude': latitude,
    'longitude': longitude,
    'accuracy': accuracy,
    'speed': speed,
    'altitude': altitude,
    'timestamp': timestamp.toIso8601String(),
  };

  factory GpsPoint.fromJson(Map<String, dynamic> json) => GpsPoint(
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    accuracy: (json['accuracy'] as num).toDouble(),
    speed: (json['speed'] as num).toDouble(),
    altitude: (json['altitude'] as num).toDouble(),
    timestamp: DateTime.parse(json['timestamp'] as String),
  );

  /// Linear interpolation between two GPS points.
  static GpsPoint lerp(GpsPoint a, GpsPoint b, double t) {
    return GpsPoint(
      latitude: a.latitude + (b.latitude - a.latitude) * t,
      longitude: a.longitude + (b.longitude - a.longitude) * t,
      accuracy: a.accuracy + (b.accuracy - a.accuracy) * t,
      speed: a.speed + (b.speed - a.speed) * t,
      altitude: a.altitude + (b.altitude - a.altitude) * t,
      timestamp: DateTime.fromMillisecondsSinceEpoch(
        (a.timestamp.millisecondsSinceEpoch +
                ((b.timestamp.millisecondsSinceEpoch -
                        a.timestamp.millisecondsSinceEpoch) *
                    t))
            .round(),
        isUtc: true,
      ),
    );
  }

  @override
  String toString() =>
      'GpsPoint(lat: $latitude, lon: $longitude, speed: ${speed.toStringAsFixed(1)}m/s, acc: ${accuracy.toStringAsFixed(1)}m)';
}
