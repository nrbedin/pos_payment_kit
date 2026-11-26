import 'package:flutter_modular/flutter_modular.dart';

import 'data/datasources/cancellation_datasource.dart';
import 'data/repositories/transactions_repository_impl.dart';
import 'domain/repositories/transactions_repository.dart';
import 'presentation/controller/transactions_controller.dart';
import 'presentation/mobx/transactions_store.dart';

/// Dependencies of the transactions module. `TransactionsLocalDatasource`,
/// `TerminalDatasource` and `PosPaymentKit` come from `CoreModule`.
void transactionsBinds(Injector i) {
  i.addLazySingleton<CancellationDatasource>(PosCancellationDatasource.new);
  i.addLazySingleton<TransactionsRepository>(TransactionsRepositoryImpl.new);
  i.addLazySingleton<TransactionsStore>(TransactionsStore.new);
  i.addLazySingleton<TransactionsController>(TransactionsController.new);
}
