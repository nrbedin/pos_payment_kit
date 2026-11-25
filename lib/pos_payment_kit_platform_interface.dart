import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'pos_payment_kit_method_channel.dart';

abstract class PosPaymentKitPlatform extends PlatformInterface {
  /// Constructs a PosPaymentKitPlatform.
  PosPaymentKitPlatform() : super(token: _token);

  static final Object _token = Object();

  static PosPaymentKitPlatform _instance = MethodChannelPosPaymentKit();

  /// The default instance of [PosPaymentKitPlatform] to use.
  ///
  /// Defaults to [MethodChannelPosPaymentKit].
  static PosPaymentKitPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [PosPaymentKitPlatform] when
  /// they register themselves.
  static set instance(PosPaymentKitPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }
}
