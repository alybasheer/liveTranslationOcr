import 'package:flutter/material.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final history = [
      "Street sign detected → Urdu",
      "Menu translated → English",
      "Document scanned → French",
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Translation History')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: history.length,
        itemBuilder: (_, i) => Card(
          child: ListTile(
            leading: const Icon(Icons.history),
            title: Text(history[i]),
          ),
        ),
      ),
    );
  }
}
