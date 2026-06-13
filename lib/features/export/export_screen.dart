import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import 'package:gotrack_cam/core/gps/gps_point.dart';
import 'package:gotrack_cam/core/fusion/sync_controller.dart';
import 'package:gotrack_cam/features/export/export_service.dart';
import 'package:gotrack_cam/features/export/ffmpeg_service.dart';
import 'package:gotrack_cam/ui/theme/app_theme.dart';

class ExportScreen extends StatefulWidget {
  const ExportScreen({
    super.key,
    required this.sessionData,
    required this.sessionPoints,
  });

  final SessionData? sessionData;
  final List<GpsPoint> sessionPoints;

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  final ExportService _exportService = ExportService();
  final FfmpegService _ffmpegService = FfmpegService();
  bool _isExporting = false;
  String? _currentAction;

  List<GpsPoint> get _points =>
      widget.sessionData?.gpsPoints ?? widget.sessionPoints;

  bool get _hasData => _points.isNotEmpty;

  bool get _hasVideo =>
      widget.sessionData?.videoPath != null &&
      widget.sessionData!.videoPath.isNotEmpty;

  Future<String> _getExportDir() async {
    final dir = await getApplicationDocumentsDirectory();
    return dir.path;
  }

  Future<void> _export(
    String action,
    Future<String?> Function(String dir) task,
  ) async {
    if (_isExporting) return;
    setState(() {
      _isExporting = true;
      _currentAction = action;
    });

    try {
      final dir = await _getExportDir();
      final result = await task(dir);
      if (mounted) {
        final message = result != null
            ? '$action saved:\n${result.split('/').last}'
            : '$action failed';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isExporting = false;
          _currentAction = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Export Data')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSessionInfoCard(),
            const SizedBox(height: 20),
            _buildExportGrid(),
            if (_isExporting) ...[
              const SizedBox(height: 24),
              _buildProgressIndicator(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSessionInfoCard() {
    final session = widget.sessionData;
    final pointCount = _points.length;

    return Card(
      color: AppTheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.info_outline, color: AppTheme.secondary, size: 20),
                SizedBox(width: 8),
                Text(
                  'Session Info',
                  style: TextStyle(
                    fontFamily: AppTheme.monoFontFamily,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
            const Divider(color: AppTheme.textSecondary, height: 20),
            _infoRow('GPS Points', '$pointCount'),
            if (session != null) ...[
              _infoRow('Duration', _formatDuration(session.duration)),
              _infoRow(
                'Start',
                _formatTime(session.startTime),
              ),
              _infoRow(
                'End',
                _formatTime(session.endTime),
              ),
              if (session.videoPath.isNotEmpty)
                _infoRow('Video', session.videoPath.split('/').last),
            ],
            if (!_hasData)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'No session data available. Record a session first.',
                  style: TextStyle(
                    fontFamily: AppTheme.monoFontFamily,
                    fontSize: 12,
                    color: AppTheme.recording,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: AppTheme.monoFontFamily,
              fontSize: 12,
              color: AppTheme.textSecondary,
            ),
          ),
          Flexible(
            child: Text(
              value,
              style: const TextStyle(
                fontFamily: AppTheme.monoFontFamily,
                fontSize: 12,
                color: AppTheme.textPrimary,
              ),
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExportGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'EXPORT OPTIONS',
          style: TextStyle(
            fontFamily: AppTheme.monoFontFamily,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppTheme.textSecondary,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.6,
          children: [
            _exportCard(
              icon: Icons.data_object,
              label: 'JSON',
              subtitle: 'Full GPS log',
              enabled: _hasData,
              onTap: () => _export(
                'JSON',
                (dir) async => _exportService.exportJson(_points, dir),
              ),
            ),
            _exportCard(
              icon: Icons.terrain,
              label: 'GPX',
              subtitle: 'GPS Exchange',
              enabled: _hasData,
              onTap: () => _export(
                'GPX',
                (dir) async => _exportService.exportGpx(_points, dir),
              ),
            ),
            _exportCard(
              icon: Icons.public,
              label: 'KML',
              subtitle: 'Google Earth',
              enabled: _hasData,
              onTap: () => _export(
                'KML',
                (dir) async => _exportService.exportKml(_points, dir),
              ),
            ),
            _exportCard(
              icon: Icons.video_settings,
              label: 'Metadata',
              subtitle: 'Embed GPS',
              enabled: _hasData && _hasVideo,
              onTap: () => _export(
                'Metadata',
                (dir) async => _ffmpegService.embedGpsMetadata(
                  videoPath: widget.sessionData!.videoPath,
                  points: _points,
                  outputDir: dir,
                ),
              ),
            ),
            _exportCard(
              icon: Icons.movie_creation,
              label: 'Re-encode',
              subtitle: 'H.264 / AAC',
              enabled: _hasVideo,
              onTap: () => _export(
                'Re-encode',
                (dir) async => _ffmpegService.exportProcessedVideo(
                  videoPath: widget.sessionData!.videoPath,
                  outputDir: dir,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _exportCard({
    required IconData icon,
    required String label,
    required String subtitle,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    final color = enabled ? AppTheme.secondary : AppTheme.textSecondary;

    return GestureDetector(
      onTap: enabled && !_isExporting ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: enabled ? AppTheme.secondary.withValues(alpha: 0.3) : Colors.transparent,
            width: 1,
          ),
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontFamily: AppTheme.monoFontFamily,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: enabled ? AppTheme.textPrimary : AppTheme.textSecondary,
              ),
            ),
            Text(
              subtitle,
              style: const TextStyle(
                fontFamily: AppTheme.monoFontFamily,
                fontSize: 10,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Column(
      children: [
        const CircularProgressIndicator(color: AppTheme.secondary),
        const SizedBox(height: 8),
        Text(
          'Exporting $_currentAction...',
          style: const TextStyle(
            fontFamily: AppTheme.monoFontFamily,
            fontSize: 12,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  String _formatDuration(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  String _formatTime(DateTime dt) {
    return '${dt.hour.toString().padLeft(2, '0')}:'
        '${dt.minute.toString().padLeft(2, '0')}:'
        '${dt.second.toString().padLeft(2, '0')}';
  }
}
