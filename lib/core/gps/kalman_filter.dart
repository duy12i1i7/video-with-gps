/// 1D Kalman filter for smoothing GPS coordinates.
class KalmanFilter1D {
  double _estimate;
  double _errorEstimate;
  final double _processNoise;
  final double _measurementNoise;
  bool _initialized = false;

  KalmanFilter1D({
    double processNoise = 0.008,
    double measurementNoise = 1.0,
  })  : _estimate = 0.0,
        _errorEstimate = 1.0,
        _processNoise = processNoise,
        _measurementNoise = measurementNoise;

  double filter(double measurement) {
    if (!_initialized) {
      _estimate = measurement;
      _errorEstimate = 1.0;
      _initialized = true;
      return _estimate;
    }

    // Prediction
    final predictionError = _errorEstimate + _processNoise;

    // Update
    final kalmanGain = predictionError / (predictionError + _measurementNoise);
    _estimate = _estimate + kalmanGain * (measurement - _estimate);
    _errorEstimate = (1 - kalmanGain) * predictionError;

    return _estimate;
  }

  void reset() {
    _initialized = false;
    _estimate = 0.0;
    _errorEstimate = 1.0;
  }
}
