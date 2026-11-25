import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:pos_payment_kit/pos_payment_kit.dart';
import 'package:pos_payment_kit/pos_payment_kit_method_channel.dart';
import 'package:pos_payment_kit/pos_payment_kit_platform_interface.dart';

class MockPosPaymentKitPlatform
    with MockPlatformInterfaceMixin
    implements PosPaymentKitPlatform {
  @override
  Future<String?> getPlatformVersion() => Future.value('42');
}

void main() {
  final PosPaymentKitPlatform initialPlatform = PosPaymentKitPlatform.instance;

  test('$MethodChannelPosPaymentKit is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelPosPaymentKit>());
  });

  test('getPlatformVersion', () async {
    final PosPaymentKit posPaymentKitPlugin = PosPaymentKit();
    final MockPosPaymentKitPlatform fakePlatform = MockPosPaymentKitPlatform();
    PosPaymentKitPlatform.instance = fakePlatform;

    expect(await posPaymentKitPlugin.getPlatformVersion(), '42');
  });
}
