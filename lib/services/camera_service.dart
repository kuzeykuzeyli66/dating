import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';

/// Kamera izni ve kontrolü için servis
class CameraService {
  static final CameraService _instance = CameraService._internal();
  factory CameraService() => _instance;
  CameraService._internal();
  
  CameraController? _controller;
  List<CameraDescription>? _cameras;
  bool _isInitialized = false;
  
  /// Kamera controller'ı döndür
  CameraController? get controller => _controller;
  
  /// Kamera başlatıldı mı?
  bool get isInitialized => _isInitialized && _controller != null && _controller!.value.isInitialized;

  /// Kamera izni kontrolü
  Future<bool> checkCameraPermission() async {
    final status = await Permission.camera.status;
    print('DEBUG CAMERA: Permission status = $status');
    return status.isGranted;
  }

  /// Kamera izni iste
  Future<bool> requestCameraPermission() async {
    print('DEBUG CAMERA: Requesting camera permission...');
    final status = await Permission.camera.request();
    print('DEBUG CAMERA: Permission request result = $status');
    
    if (status.isPermanentlyDenied) {
      print('DEBUG CAMERA: Permission permanently denied');
      return false;
    }
    
    return status.isGranted;
  }

  /// Kamerayı başlat (sadece ön kamera)
  Future<bool> initializeCamera() async {
    print('DEBUG CAMERA: initializeCamera() called');
    try {
      // İzin kontrolü
      final hasPermission = await checkCameraPermission();
      print('DEBUG CAMERA: Has permission = $hasPermission');
      
      if (!hasPermission) {
        final granted = await requestCameraPermission();
        print('DEBUG CAMERA: Permission granted after request = $granted');
        if (!granted) {
          print('DEBUG CAMERA: Camera permission not granted, returning false');
          return false;
        }
      }

      // Kameraları al
      print('DEBUG CAMERA: Getting available cameras...');
      _cameras = await availableCameras();
      print('DEBUG CAMERA: Found ${_cameras?.length ?? 0} cameras');
      
      if (_cameras == null || _cameras!.isEmpty) {
        print('DEBUG CAMERA: No cameras available');
        return false;
      }

      // Ön kamerayı bul
      CameraDescription? frontCamera;
      for (var camera in _cameras!) {
        print('DEBUG CAMERA: Camera: ${camera.name}, direction: ${camera.lensDirection}');
        if (camera.lensDirection == CameraLensDirection.front) {
          frontCamera = camera;
          break;
        }
      }

      // Ön kamera yoksa ilk kamerayı kullan
      final cameraToUse = frontCamera ?? _cameras!.first;
      print('DEBUG CAMERA: Using camera: ${cameraToUse.name}');

      // Controller oluştur
      _controller = CameraController(
        cameraToUse,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      print('DEBUG CAMERA: Initializing controller...');
      await _controller!.initialize();
      _isInitialized = true;
      print('DEBUG CAMERA: Camera initialized successfully!');
      return true;
    } catch (e, stack) {
      print('DEBUG CAMERA: ERROR - $e');
      print('DEBUG CAMERA: Stack - $stack');
      _isInitialized = false;
      return false;
    }
  }

  /// Kamerayı durdur
  Future<void> disposeCamera() async {
    if (_controller != null) {
      await _controller!.dispose();
      _controller = null;
      _isInitialized = false;
      print('DEBUG CAMERA: Camera disposed');
    }
  }

  /// İzin durumunu kontrol et
  Future<PermissionStatus> getCameraPermissionStatus() async {
    return await Permission.camera.status;
  }

  /// Ayarlar sayfasını aç (izin kalıcı reddedilmişse)
  Future<bool> openSettings() async {
    return await openAppSettings();
  }
}
