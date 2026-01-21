import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Settings")),
      body: ListView(
        children: const [
          SwitchListTile(
            value: true,
            onChanged: null,
            title: Text("Auto Translation"),
          ),
          ListTile(
            leading: Icon(Icons.language),
            title: Text("Default Language"),
            subtitle: Text("English"),
          ),
          ListTile(
            leading: Icon(Icons.bluetooth),
            title: Text("Reconnect Glasses"),
          ),
        ],
      ),
    );
  }
}
