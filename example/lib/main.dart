import 'package:flutter/material.dart';

// Placeholder app. It is replaced by the flutter_modular + MobX checkout app
// in a later step, once the native side is in place.
void main() {
  runApp(const DemoApp());
}

class DemoApp extends StatelessWidget {
  const DemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'POS Checkout Demo',
      home: Scaffold(
        appBar: AppBar(title: const Text('POS Checkout Demo')),
        body: const Center(child: Text('Coming soon')),
      ),
    );
  }
}
