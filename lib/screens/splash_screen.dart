import 'package:flutter/material.dart';
import 'pairing_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const PairingScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.remove_red_eye, size: 80, color: Colors.white),
          const SizedBox(height: 20),
          const Text("TransVision",
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
          const Text("Smart Eyeglass Translator"),
        ]),
      ),
    );
  }
}
