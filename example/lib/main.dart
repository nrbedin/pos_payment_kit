import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pos_payment_kit/pos_payment_kit.dart';

// Placeholder app from the plugin template. It is replaced by the
// flutter_modular + MobX checkout app in a later step.
void main() {
  runApp(const DemoApp());
}

class DemoApp extends StatefulWidget {
  const DemoApp({super.key});

  @override
  State<DemoApp> createState() => _DemoAppState();
}

class _DemoAppState extends State<DemoApp> {
  final _plugin = PosPaymentKit();
  String _platformVersion = 'Unknown';

  @override
  void initState() {
    super.initState();
    _loadPlatformVersion();
  }

  Future<void> _loadPlatformVersion() async {
    String version;
    try {
      version = await _plugin.getPlatformVersion() ?? 'Unknown';
    } on PlatformException {
      version = 'Failed to get platform version.';
    }
    if (!mounted) return;
    setState(() => _platformVersion = version);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'POS Checkout Demo',
      home: Scaffold(
        appBar: AppBar(title: const Text('POS Checkout Demo')),
        body: Center(child: Text('Running on: $_platformVersion')),
      ),
    );
  }
}
