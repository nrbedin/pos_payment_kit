import 'package:mobx/mobx.dart';

import 'checkout_state.dart';

part 'checkout_store.g.dart';

/// Observable state of the checkout screen.
///
/// It only holds the state; `CheckoutController` decides the transitions.
class CheckoutStore = CheckoutStoreBase with _$CheckoutStore;

/// Base of [CheckoutStore], used by mobx_codegen.
abstract class CheckoutStoreBase with Store {
  /// Current state.
  @observable
  CheckoutState state = const EnteringPayment();

  /// Whether a payment runs. While it does, the operator cannot leave.
  @computed
  bool get isProcessing => state is ProcessingPayment;

  /// Changes the state.
  @action
  void setState(CheckoutState value) => state = value;
}
