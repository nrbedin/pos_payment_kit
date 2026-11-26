import 'package:pos_payment_kit/pos_payment_kit.dart';

import '../../../../core/data/terminal_datasource.dart';
import '../models/cancellation_result_model.dart';

/// Cancels transactions on the terminal through the pos_payment_kit plugin.
abstract interface class CancellationDatasource {
  /// Cancels [transactionId] and returns the plugin result.
  ///
  /// Throws a [PosPaymentException] when the cancellation cannot start.
  Future<CancellationResultModel> cancel(String transactionId);
}

/// [CancellationDatasource] on top of [PosPaymentKit].
class PosCancellationDatasource implements CancellationDatasource {
  /// Creates the datasource.
  PosCancellationDatasource(this._kit, this._terminal);

  final PosPaymentKit _kit;
  final TerminalDatasource _terminal;

  @override
  Future<CancellationResultModel> cancel(String transactionId) async {
    await _terminal.ensureReady();
    final result = await _kit.cancel(transactionId);
    return CancellationResultModel.fromPlugin(result);
  }
}
