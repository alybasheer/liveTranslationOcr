import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:translator/translator.dart';

class TranslationViewModel extends ChangeNotifier {
  String selectedLanguage = "en";
  String capturedText = "";
  String translatedText = "";
  bool isProcessing = false;
  String? error;

  final FlutterTts _flutterTts = FlutterTts();
  final ImagePicker _picker = ImagePicker();
  final GoogleTranslator _translator = GoogleTranslator();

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
      error = null;

      // Open camera
      final XFile? image = await _picker.pickImage(source: ImageSource.camera);

      if (image == null) {
        setProcessing(false);
        return; // User cancelled
      }

      final inputImage = InputImage.fromFilePath(image.path);

      // Use Latin script for text recognition (works for most languages)
      final textRecognizer = TextRecognizer(
        script: TextRecognitionScript.latin,
      );

      final RecognizedText recognizedText =
          await textRecognizer.processImage(inputImage);

      await textRecognizer.close();

      // Extract text
      capturedText = recognizedText.text;

      if (capturedText.isEmpty) {
        error = "No text found in image";
        notifyListeners();
      }

      // Translate captured text
      await translateCapturedText();
    } catch (e) {
      error = "Error capturing text: $e";
      print("Error capturing or translating text: $e");
      notifyListeners();
    } finally {
      setProcessing(false);
    }
  }

  // Real translation using Google Translator
  Future<void> translateCapturedText() async {
    if (capturedText.isEmpty) return;

    setProcessing(true);
    error = null;

    try {
      // Detect source language
      final sourceLanguage = 'auto'; // Auto-detect

      // Map our language codes to translator language codes
      String targetLanguageCode = 'en';
      switch (selectedLanguage) {
        case 'ur':
          targetLanguageCode = 'ur';
          break;
        case 'de':
          targetLanguageCode = 'de';
          break;
        case 'es':
          targetLanguageCode = 'es';
          break;
        case 'fr':
          targetLanguageCode = 'fr';
          break;
        case 'en':
        default:
          targetLanguageCode = 'en';
      }

      // Perform translation
      final translation = await _translator.translate(
        capturedText,
        from: sourceLanguage,
        to: targetLanguageCode,
      );

      translatedText = translation.toString();
      notifyListeners();
    } catch (e) {
      error = "Translation failed: $e";
      print("Translation error: $e");
      notifyListeners();
    } finally {
      setProcessing(false);
    }
  }

  Future<void> speak() async {
    if (translatedText.isEmpty) {
      error = "No text to speak";
      notifyListeners();
      return;
    }

    try {
      // Set language for TTS
      String ttsLanguage = 'en-US';
      switch (selectedLanguage) {
        case 'ur':
          ttsLanguage = 'ur-PK';
          break;
        case 'de':
          ttsLanguage = 'de-DE';
          break;
        case 'es':
          ttsLanguage = 'es-ES';
          break;
        case 'fr':
          ttsLanguage = 'fr-FR';
          break;
        default:
          ttsLanguage = 'en-US';
      }

      await _flutterTts.setLanguage(ttsLanguage);
      await _flutterTts.speak(translatedText);
    } catch (e) {
      error = "Speech error: $e";
      print("TTS error: $e");
      notifyListeners();
    }
  }
}
