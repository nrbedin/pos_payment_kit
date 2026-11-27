import 'dart:async';

import '../../../../core/domain/payment_method.dart';
import '../../../../core/formatters/money.dart';
import '../../domain/entities/checkout_request.dart';
import '../../domain/entities/payment_outcome.dart';
import '../../domain/exceptions/checkout_exception.dart';
import '../../domain/repositories/checkout_repository.dart';
import '../mobx/checkout_state.dart';
import '../mobx/checkout_store.dart';

/// Rules of the checkout screen.
///
/// Flow: [EnteringPayment] → [ProcessingPayment] (live terminal messages) →
/// [ShowingReceipt], [PaymentNotApproved] or [CheckoutFailed], and back to
/// [EnteringPayment] or another try.
class CheckoutController {
  /// Creates the controller.
  CheckoutController(this._repository, this.store);

  /// Highest amount accepted in the form: R$ 100.000,00.
  static const maxAmountInCents = 10000000;

  final CheckoutRepository _repository;

  /// Observable state of the screen.
  final CheckoutStore store;

  StreamSubscription<Object>? _messages;
  var _sequence = 0;
  var _disposed = false;

  /// Checks the form and starts the payment.
  ///
  /// [amountText] accepts `1.234,56`, `25,90`, `25.90` or `25`.
  Future<void> submit({
    required String amountText,
    required PaymentMethod method,
    int installments = 1,
  }) async {
    if (store.isProcessing) return;
    final cents = parseAmountToCents(amountText);
    final error = switch (cents) {
      null || <= 0 => PaymentFormError.invalidAmount,
      > maxAmountInCents => PaymentFormError.amountTooHigh,
      _ when installments > 1 && !method.allowsInstallments =>
        PaymentFormError.installmentsNotAllowed,
      _ => null,
    };
    if (cents == null || error != null) {
      store.setState(EnteringPayment(error: error));
      return;
    }
    await _run(CheckoutRequest(
      orderId: _nextOrderId(),
      amountInCents: cents,
      method: method,
      installments: installments,
    ));
  }

  /// Tries the last payment again, with a new order id.
  Future<void> retry() async {
    final request = switch (store.state) {
      PaymentNotApproved(:final request) => request,
      CheckoutFailed(:final request, :final canRetry) when canRetry => request,
      _ => null,
    };
    if (request == null) return;
    await _run(request.retryAs(_nextOrderId()));
  }

  /// Goes back to an empty form. Does nothing while a payment runs.
  void newPayment() {
    if (store.isProcessing) return;
    store.setState(const EnteringPayment());
  }

  Future<void> _run(CheckoutRequest request) async {
    store.setState(ProcessingPayment(request: request));
    // Listen before paying, so no early terminal message is lost.
    _messages = _repository.messages
        .where((message) =>
            message.orderId == null || message.orderId == request.orderId)
        .listen((message) {
      final current = store.state;
      if (current is ProcessingPayment &&
          current.request.orderId == request.orderId) {
        store.setState(current.withMessage(message));
      }
    }, onError: (Object _) {
      // A bad event does not stop the payment; the result still comes.
    });

    CheckoutState next;
    try {
      next = switch (await _repository.pay(request)) {
        ApprovedPayment(:final receipt) => ShowingReceipt(receipt),
        RejectedPayment(:final reason) =>
          PaymentNotApproved(request: request, reason: reason),
      };
    } on CheckoutException catch (error) {
      next = CheckoutFailed(request: request, failure: error.failure);
    } catch (_) {
      // Never leave the screen stuck on "processing".
      next = CheckoutFailed(
        request: request,
        failure: CheckoutFailure.unexpected,
      );
    } finally {
      _stopListening();
    }
    if (!_disposed) store.setState(next);
  }

  /// Not awaited on purpose: nothing depends on the cancel finishing, and
  /// the future it returns can belong to the root zone (it would never
  /// complete inside fake_async).
  void _stopListening() {
    unawaited(_messages?.cancel());
    _messages = null;
  }

  String _nextOrderId() {
    _sequence++;
    final stamp = DateTime.now().millisecondsSinceEpoch.toRadixString(36);
    return 'ORD-${stamp.toUpperCase()}-$_sequence';
  }

  /// Stops listening to the terminal.
  void dispose() {
    _disposed = true;
    _stopListening();
  }
}
