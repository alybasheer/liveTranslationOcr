import 'package:flutter/material.dart';
class AccessibilityScreen extends StatelessWidget {
  const AccessibilityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Accessibility")),
      body: ListView(
        children: const [
          SwitchListTile(
            value: true,
            onChanged: null,
            title: Text("Voice Feedback"),
          ),
          SwitchListTile(
            value: false,
            onChanged: null,
            title: Text("High Contrast Mode"),
          ),
          SwitchListTile(
            value: true,
            onChanged: null,
            title: Text("Large Text"),
          ),
        ],
      ),
    );
  }
}

