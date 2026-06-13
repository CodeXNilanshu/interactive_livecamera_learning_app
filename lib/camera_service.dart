import 'package:camera/camera.dart';

class CameraService {
  static List<CameraDescription> cameras = [];

  static Future<void> initialize() async {
    cameras = await availableCameras();
  }

  static CameraDescription? get backCamera {
    if (cameras.isEmpty) return null;
    try {
      return cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
      );
    } catch (_) {
      return cameras.first;
    }
  }
}
