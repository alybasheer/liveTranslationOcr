import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_ml_kit/google_ml_kit.dart';

class TranslationViewModel extends ChangeNotifier {
  String selectedLanguage = "en";
  String capturedText = "";
  String translatedText = "";
  bool isProcessing = false;

  final FlutterTts _flutterTts = FlutterTts();

  final ImagePicker _picker = ImagePicker();

  void changeLanguage(String lang) {
    selectedLanguage = lang;
    notifyListeners();
  }

  void setProcessing(bool value) {
    isProcessing = value;
    notifyListeners();
  }

  // Open camera, capture text, and translate it
  Future<void> captureAndTranslate() async {
    try {
      setProcessing(true);

      // Open camera
      final XFile? image = await _picker.pickImage(source: ImageSource.camera);

      if (image == null) {
        setProcessing(false);
        return; // User cancelled
      }

      final inputImage = InputImage.fromFilePath(image.path);
      final textRecognizer = GoogleMlKit.vision.textRecognizer();
      final RecognizedText recognizedText =
      await textRecognizer.processImage(inputImage);
      await textRecognizer.close();

      // Extract text
      capturedText = recognizedText.text;

      // Translate captured text
      await translateCapturedText();
    } catch (e) {
      print("Error capturing or translating text: $e");
    } finally {
      setProcessing(false);
    }
  }

  // Dummy translation logic (replace with real API)
  Future<void> translateCapturedText() async {
    if (capturedText.isEmpty) return;

    setProcessing(true);
    await Future.delayed(const Duration(seconds: 1));

    switch (selectedLanguage) {
      case "ur":
        translatedText = "ہیلو دنیا"; // Example
        break;
      case "de":
        translatedText = "Hallo Welt";
        break;
      case "en":
      default:
        translatedText = capturedText;
    }

    notifyListeners();
    setProcessing(false);
  }

  Future<void> speak() async {
    if (translatedText.isEmpty) return;

    await _flutterTts.setLanguage(selectedLanguage);
    await _flutterTts.speak(translatedText);
  }
}
