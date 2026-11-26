import 'package:flutter_modular/flutter_modular.dart';

import 'data/datasources/payment_datasource.dart';
import 'data/repositories/checkout_repository_impl.dart';
import 'domain/repositories/checkout_repository.dart';
import 'presentation/controller/checkout_controller.dart';
import 'presentation/mobx/checkout_store.dart';

/// Dependencies of the checkout module.
///
/// The injector fills each constructor by type (`PosPaymentDatasource.new`
/// gets the `PosPaymentKit` and `TerminalDatasource` exported by
/// `CoreModule`). Each contract is registered with its interface type, so
/// the controller only knows [CheckoutRepository].
void checkoutBinds(Injector i) {
  i.addLazySingleton<PaymentDatasource>(PosPaymentDatasource.new);
  i.addLazySingleton<CheckoutRepository>(CheckoutRepositoryImpl.new);
  i.addLazySingleton<CheckoutStore>(CheckoutStore.new);
  i.addLazySingleton<CheckoutController>(
    CheckoutController.new,
    config: BindConfig(onDispose: (controller) => controller.dispose()),
  );
}
