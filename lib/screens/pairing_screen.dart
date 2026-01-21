import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/ble_viewmodel.dart';
import 'live_translation_screen.dart';

class PairingScreen extends StatelessWidget {
  const PairingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bleVM = Provider.of<BleViewModel>(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Device Setup")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            SwitchListTile(
              title: const Text("Demo Mode (Use Mobile Camera)"),
              value: bleVM.demoMode,
              onChanged: bleVM.toggleDemoMode,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LiveTranslationScreen(),
                  ),
                );
              },
              child: const Text("Continue"),
            ),
          ],
        ),
      ),
    );
  }
}
