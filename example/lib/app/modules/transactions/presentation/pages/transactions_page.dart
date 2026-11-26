import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../../../core/formatters/date_time.dart';
import '../../../../core/formatters/money.dart';
import '../../domain/entities/transaction.dart';
import '../controller/transactions_controller.dart';
import '../mobx/transactions_state.dart';
import '../widgets/status_chip.dart';

/// History of approved payments, newest first.
class TransactionsPage extends StatefulWidget {
  /// Creates the screen.
  const TransactionsPage({super.key});

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  final _controller = Modular.get<TransactionsController>();

  @override
  void initState() {
    super.initState();
    _controller.loadHistory();
  }

  void _open(Transaction transaction) {
    Modular.to.pushNamed('/transactions/${transaction.id}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transactions')),
      body: Observer(
        builder: (_) => switch (_controller.store.history) {
          HistoryLoading() => const Center(child: CircularProgressIndicator()),
          HistoryEmpty() => const _Message(
              key: Key('history-empty'),
              icon: Icons.receipt_long_outlined,
              text: 'No payments yet. Approved payments show up here.',
            ),
          HistoryFailed(:final message) => _Message(
              icon: Icons.error_outline,
              text: message,
              action: TextButton(
                onPressed: _controller.loadHistory,
                child: const Text('Try again'),
              ),
            ),
          HistoryLoaded(:final transactions) => RefreshIndicator(
              onRefresh: _controller.loadHistory,
              child: ListView.separated(
                key: const Key('history-list'),
                itemCount: transactions.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, index) {
                  final transaction = transactions[index];
                  return ListTile(
                    key: Key('transaction-${transaction.id}'),
                    title: Text(formatCents(transaction.amountInCents)),
                    subtitle: Text(
                      '${transaction.methodLabel} · '
                      '${formatDateTime(transaction.approvedAt)}',
                    ),
                    trailing: StatusChip(transaction.status),
                    onTap: () => _open(transaction),
                  );
                },
              ),
            ),
        },
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.text,
    this.action,
    super.key,
  });

  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center),
            if (action != null) action!,
          ],
        ),
      ),
    );
  }
}
