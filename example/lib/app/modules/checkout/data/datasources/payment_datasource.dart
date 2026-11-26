import 'package:pos_payment_kit/pos_payment_kit.dart';

import '../../../../core/data/terminal_datasource.dart';
import '../models/payment_request_model.dart';
import '../models/payment_result_model.dart';
import '../models/terminal_message_model.dart';

/// Talks to the terminal through the pos_payment_kit plugin.
abstract interface class PaymentDatasource {
  /// Runs a payment and returns the plugin result.
  ///
  /// Throws a [PosPaymentException] when the payment cannot start.
  Future<PaymentResultModel> pay(PaymentRequestModel request);

  /// Terminal events.
  Stream<TerminalMessageModel> get messages;
}

/// [PaymentDatasource] on top of [PosPaymentKit].
class PosPaymentDatasource implements PaymentDatasource {
  /// Creates the datasource.
  PosPaymentDatasource(this._kit, this._terminal);

  final PosPaymentKit _kit;
  final TerminalDatasource _terminal;

  @override
  Future<PaymentResultModel> pay(PaymentRequestModel request) async {
    await _terminal.ensureReady();
    final result = await _kit.pay(request.toPlugin());
    return PaymentResultModel.fromPlugin(result);
  }

  @override
  Stream<TerminalMessageModel> get messages =>
      _kit.events.map(TerminalMessageModel.fromPlugin);
}
