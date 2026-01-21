import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class OCRService {
  final ImagePicker _picker = ImagePicker();

  Future<String> captureAndExtractText() async {
    final image = await _picker.pickImage(source: ImageSource.camera);
    if (image == null) return "";

    final inputImage = InputImage.fromFile(File(image.path));
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);

    final result = await recognizer.processImage(inputImage);
    recognizer.close();

    return result.text;
  }
}
