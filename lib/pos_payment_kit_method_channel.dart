import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'pos_payment_kit_platform_interface.dart';

/// An implementation of [PosPaymentKitPlatform] that uses method channels.
class MethodChannelPosPaymentKit extends PosPaymentKitPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('pos_payment_kit');

  @override
  Future<String?> getPlatformVersion() async {
    final version =
        await methodChannel.invokeMethod<String>('getPlatformVersion');
    return version;
  }
}
