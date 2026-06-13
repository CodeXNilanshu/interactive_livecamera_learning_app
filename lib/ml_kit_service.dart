import 'dart:io';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';

class MlKitService {
  static final MlKitService _instance = MlKitService._internal();
  factory MlKitService() => _instance;
  MlKitService._internal();

  ImageLabeler? _labeler;

  void initialize() {
    final options = ImageLabelerOptions(confidenceThreshold: 0.55);
    _labeler = ImageLabeler(options: options);
  }

  Future<List<String>> labelImage(String imagePath) async {
    _labeler ??= ImageLabeler(
      options: ImageLabelerOptions(confidenceThreshold: 0.55),
    );

    final inputImage = InputImage.fromFile(File(imagePath));
    final labels = await _labeler!.processImage(inputImage);

    // Sort by confidence descending, return top labels
    labels.sort((a, b) => b.confidence.compareTo(a.confidence));

    return labels
        .where((l) => l.confidence >= 0.55)
        .take(10)
        .map((l) => l.label)
        .toList();
  }

  void dispose() {
    _labeler?.close();
    _labeler = null;
  }
}
