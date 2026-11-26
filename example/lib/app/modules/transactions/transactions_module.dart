import 'package:flutter_modular/flutter_modular.dart';

import '../../core/core_module.dart';
import 'presentation/pages/transaction_detail_page.dart';
import 'presentation/pages/transactions_page.dart';
import 'transactions_binds.dart';

/// History of approved payments, with detail and cancellation.
///
/// Routes, under `/transactions`: `/` (list) and `/:id` (detail).
class TransactionsModule extends Module {
  @override
  List<Module> get imports => [CoreModule()];

  @override
  void binds(Injector i) => transactionsBinds(i);

  @override
  void routes(RouteManager r) {
    r
      ..child('/', child: (_) => const TransactionsPage())
      ..child(
        '/:id',
        child: (_) =>
            TransactionDetailPage(transactionId: r.args.params['id'] as String),
      );
  }
}
