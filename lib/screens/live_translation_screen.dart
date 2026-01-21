import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/translation_viewmodel.dart';

class LiveTranslationScreen extends StatelessWidget {
  const LiveTranslationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<TranslationViewModel>(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Live Translation")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Language selector
            DropdownButton<String>(
              value: vm.selectedLanguage,
              items: const [
                DropdownMenuItem(value: "en", child: Text("English")),
                DropdownMenuItem(value: "ur", child: Text("Urdu")),
                DropdownMenuItem(value: "de", child: Text("German")),
              ],
              onChanged: (val) => vm.changeLanguage(val!),
            ),
            const SizedBox(height: 20),

            // Capture & Translate button
            ElevatedButton(
              onPressed: vm.isProcessing ? null : () async {
                await vm.captureAndTranslate();
              },
              child: const Text("Capture & Translate"),
            ),
            const SizedBox(height: 10),

            // Translate Captured Text button
            ElevatedButton(
              onPressed: vm.capturedText.isEmpty || vm.isProcessing
                  ? null
                  : () async {
                vm.setProcessing(true);
                await vm.translateCapturedText();
                vm.setProcessing(false);
              },
              child: const Text("Translate Captured Text"),
            ),
            const SizedBox(height: 20),

            // Loading indicator
            if (vm.isProcessing)
              const Center(child: CircularProgressIndicator())
            else
            // Display translated text
              Text(
                vm.translatedText.isEmpty
                    ? "No translation yet"
                    : vm.translatedText,
                style: const TextStyle(fontSize: 18),
              ),
            const SizedBox(height: 20),

            // Speak button
            ElevatedButton(
              onPressed: vm.translatedText.isEmpty ? null : vm.speak,
              child: const Text("Speak"),
            ),
          ],
        ),
      ),
    );
  }
}
