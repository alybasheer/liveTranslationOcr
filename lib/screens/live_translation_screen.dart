import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:transvision/screens/extracts_screen.dart';
import 'package:transvision/screens/history_screen.dart';

import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/extract_viewmodel.dart';
import '../viewmodels/history_viewmodel.dart';
import '../viewmodels/translation_viewmodel.dart';

class LiveTranslationScreen extends StatefulWidget {
  const LiveTranslationScreen({super.key});

  @override
  State<LiveTranslationScreen> createState() => _LiveTranslationScreenState();
}

class _LiveTranslationScreenState extends State<LiveTranslationScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _saveToHistory(
      BuildContext context, TranslationViewModel vm) async {
    final authVm = Provider.of<AuthViewModel>(context, listen: false);
    final historyVm = Provider.of<HistoryViewModel>(context, listen: false);

    if (authVm.currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login first')),
      );
      return;
    }

    final success = await historyVm.addToHistory(
      userId: authVm.currentUser!.id,
      action: 'translation',
      data: {
        'original_text': vm.capturedText,
        'translated_text': vm.translatedText,
        'language': vm.selectedLanguage,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? 'Saved to history' : 'Failed to save'),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  }

  Future<void> _saveAsExtract(
      BuildContext context, TranslationViewModel vm) async {
    final authVm = Provider.of<AuthViewModel>(context, listen: false);
    final extractVm = Provider.of<ExtractViewModel>(context, listen: false);

    if (authVm.currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login first')),
      );
      return;
    }

    if (vm.capturedText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No text to save')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Save Extract'),
        content: TextField(
          decoration: const InputDecoration(
            hintText: 'Enter a title for this extract',
            border: OutlineInputBorder(),
          ),
          onChanged: (value) {},
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);

              final success = await extractVm.createExtract(
                userId: authVm.currentUser!.id,
                title: 'Extract ${DateTime.now().toString()}',
                content: {
                  'original_text': vm.capturedText,
                  'translated_text': vm.translatedText,
                  'language': vm.selectedLanguage,
                  'status': 'active',
                },
              );

              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                        success ? 'Extract saved' : 'Failed to save extract'),
                    backgroundColor: success ? Colors.green : Colors.red,
                  ),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<TranslationViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("TransVision"),
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.translate), text: "Translate"),
            Tab(icon: Icon(Icons.history), text: "History"),
            Tab(icon: Icon(Icons.image_search), text: "Extracts"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Translation Tab
          _buildTranslationTab(context, vm),
          // History Tab
          const HistoryScreen(),
          // Extracts Tab
          const ExtractsScreen(),
        ],
      ),
    );
  }

  Widget _buildTranslationTab(BuildContext context, TranslationViewModel vm) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Language Selector Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Target Language',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButton<String>(
                      isExpanded: true,
                      value: vm.selectedLanguage,
                      items: const [
                        DropdownMenuItem(value: "en", child: Text("English")),
                        DropdownMenuItem(value: "ur", child: Text("Urdu")),
                        DropdownMenuItem(value: "de", child: Text("German")),
                        DropdownMenuItem(value: "es", child: Text("Spanish")),
                        DropdownMenuItem(value: "fr", child: Text("French")),
                      ],
                      onChanged: (val) {
                        if (val != null) vm.changeLanguage(val);
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Error Display
            if (vm.error != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade100,
                  border: Border.all(color: Colors.red),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error, color: Colors.red),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        vm.error!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 20),

            // Action Buttons
            ElevatedButton.icon(
              onPressed: vm.isProcessing
                  ? null
                  : () async => await vm.captureAndTranslate(),
              icon: const Icon(Icons.photo_camera),
              label: const Text("Capture & Translate"),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
            const SizedBox(height: 12),

            ElevatedButton.icon(
              onPressed: vm.capturedText.isEmpty || vm.isProcessing
                  ? null
                  : () async {
                      vm.setProcessing(true);
                      await vm.translateCapturedText();
                      vm.setProcessing(false);
                    },
              icon: const Icon(Icons.translate),
              label: const Text("Re-translate"),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
            const SizedBox(height: 20),

            // Captured Text Display
            if (vm.capturedText.isNotEmpty)
              Card(
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Captured Text',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        vm.capturedText,
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 20),

            // Loading Indicator or Translation Result
            if (vm.isProcessing)
              const Center(child: CircularProgressIndicator())
            else if (vm.translatedText.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    color: Colors.green.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Translation',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            vm.translatedText,
                            style: const TextStyle(fontSize: 18),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: vm.speak,
                    icon: const Icon(Icons.volume_up),
                    label: const Text("Speak"),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _saveToHistory(context, vm),
                          icon: const Icon(Icons.history),
                          label: const Text("Save to History"),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            backgroundColor: Colors.blue,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _saveAsExtract(context, vm),
                          icon: const Icon(Icons.bookmark),
                          label: const Text("Save Extract"),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            backgroundColor: Colors.green,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              )
            else
              Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 48,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No translation yet',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
