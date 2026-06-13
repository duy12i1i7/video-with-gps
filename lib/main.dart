import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gotrack_cam/core/camera/camera_service.dart';
import 'package:gotrack_cam/core/gps/gps_service.dart';
import 'package:gotrack_cam/features/export/export_screen.dart';
import 'package:gotrack_cam/features/map_live/live_map_screen.dart';
import 'package:gotrack_cam/features/recorder/recorder_controller.dart';
import 'package:gotrack_cam/features/recorder/recorder_screen.dart';
import 'package:gotrack_cam/ui/theme/app_theme.dart';
import 'package:geolocator/geolocator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  final cameras = await availableCameras();
  final cameraService = CameraService(cameras);
  final gpsService = GpsService();

  await _requestGpsPermission();
  await cameraService.initialize();

  final recorderController = RecorderController(cameraService, gpsService);

  runApp(
    MyApp(
      cameraService: cameraService,
      gpsService: gpsService,
      recorderController: recorderController,
    ),
  );
}

Future<void> _requestGpsPermission() async {
  final serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) return;

  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
}

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
    required this.cameraService,
    required this.gpsService,
    required this.recorderController,
  });

  final CameraService cameraService;
  final GpsService gpsService;
  final RecorderController recorderController;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GoTrack Cam',
      theme: AppTheme.darkTheme,
      debugShowCheckedModeBanner: false,
      home: MainScreen(
        cameraService: cameraService,
        gpsService: gpsService,
        recorderController: recorderController,
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({
    super.key,
    required this.cameraService,
    required this.gpsService,
    required this.recorderController,
  });

  final CameraService cameraService;
  final GpsService gpsService;
  final RecorderController recorderController;

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          RecorderScreen(
            cameraService: widget.cameraService,
            gpsService: widget.gpsService,
            recorderController: widget.recorderController,
          ),
          LiveMapScreen(gpsService: widget.gpsService),
          ExportScreen(
            sessionData: widget.recorderController.lastSession,
            sessionPoints: widget.gpsService.sessionPoints,
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        backgroundColor: AppTheme.surface,
        selectedItemColor: AppTheme.secondary,
        unselectedItemColor: AppTheme.textSecondary,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: const TextStyle(
          fontFamily: AppTheme.monoFontFamily,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: const TextStyle(
          fontFamily: AppTheme.monoFontFamily,
          fontSize: 11,
        ),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.videocam),
            label: 'Record',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Map',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.file_download),
            label: 'Export',
          ),
        ],
      ),
    );
  }
}
