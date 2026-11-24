import 'pos_payment_kit_platform_interface.dart';

class PosPaymentKit {
  Future<String?> getPlatformVersion() {
    return PosPaymentKitPlatform.instance.getPlatformVersion();
  }
}
