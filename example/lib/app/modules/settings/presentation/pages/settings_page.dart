import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../../../core/domain/terminal_settings.dart';
import '../controller/settings_controller.dart';
import '../mobx/settings_state.dart';

/// Terminal settings: gateway, terminal id and payment timeout.
class SettingsPage extends StatefulWidget {
  /// Creates the screen.
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _controller = Modular.get<SettingsController>();

  @override
  void initState() {
    super.initState();
    _controller.load();
  }

  @override
  Widget build(BuildContext context) {
    final store = _controller.store;
    return Observer(
      // No way back while the terminal restarts.
      builder: (_) => PopScope(
        canPop: !store.isApplying,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Settings'),
            automaticallyImplyLeading: !store.isApplying,
          ),
          body: switch (store.load) {
            SettingsLoading() =>
              const Center(child: CircularProgressIndicator()),
            SettingsLoaded(:final settings) => _SettingsForm(
                // A new key fills the form again after the settings change.
                key: ValueKey(settings),
                initial: settings,
                controller: _controller,
              ),
          },
        ),
      ),
    );
  }
}

class _SettingsForm extends StatefulWidget {
  const _SettingsForm({
    required this.initial,
    required this.controller,
    super.key,
  });

  final TerminalSettings initial;
  final SettingsController controller;

  @override
  State<_SettingsForm> createState() => _SettingsFormState();
}

class _SettingsFormState extends State<_SettingsForm> {
  late var _gateway = widget.initial.gateway;
  late final _terminalId =
      TextEditingController(text: widget.initial.terminalId);
  late var _timeout = SettingsController.timeouts.contains(
    widget.initial.paymentTimeout,
  )
      ? widget.initial.paymentTimeout
      : SettingsController.timeouts.first;

  @override
  void dispose() {
    _terminalId.dispose();
    super.dispose();
  }

  void _apply() => widget.controller.apply(
        gateway: _gateway,
        terminalIdText: _terminalId.text,
        paymentTimeout: _timeout,
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final store = widget.controller.store;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Observer(
          builder: (_) => Card(
            child: ListTile(
              key: const Key('terminal-status'),
              leading: Icon(
                store.status?.initialized ?? false
                    ? Icons.point_of_sale
                    : Icons.power_settings_new,
              ),
              title: const Text('Terminal'),
              subtitle: Text(store.status?.label ?? 'Unknown'),
              trailing: IconButton(
                tooltip: 'Refresh',
                onPressed: widget.controller.refreshStatus,
                icon: const Icon(Icons.refresh),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text('Gateway', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        SegmentedButton<Gateway>(
          segments: [
            for (final gateway in Gateway.values)
              ButtonSegment(
                value: gateway,
                label: Text(gateway.label, key: Key('gateway-${gateway.name}')),
              ),
          ],
          selected: {_gateway},
          showSelectedIcon: false,
          onSelectionChanged: (selection) =>
              setState(() => _gateway = selection.single),
        ),
        const SizedBox(height: 8),
        Text(
          switch (_gateway) {
            Gateway.simPay =>
              'Blocking SDK, run on a background thread. One "processing" '
                  'message per payment.',
            Gateway.novaPay =>
              'Callback SDK with live screen messages: insert the card, '
                  'enter the PIN, remove the card.',
          },
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 24),
        TextField(
          key: const Key('terminal-id'),
          controller: _terminalId,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(
            labelText: 'Terminal id',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<Duration>(
          key: const Key('timeout'),
          value: _timeout,
          decoration: const InputDecoration(
            labelText: 'Payment timeout',
            border: OutlineInputBorder(),
          ),
          items: [
            for (final timeout in SettingsController.timeouts)
              DropdownMenuItem(
                value: timeout,
                child: Text('${timeout.inSeconds} seconds'),
              ),
          ],
          onChanged: (value) => setState(() => _timeout = value ?? _timeout),
        ),
        const SizedBox(height: 24),
        Observer(
          builder: (_) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ...switch (store.apply) {
                ApplyIdle() => const <Widget>[],
                Applying(:final target) => [
                    _Note(
                      key: const Key('applying'),
                      icon: const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      text: 'Restarting the terminal with '
                          '${target.gateway.label}...',
                    ),
                  ],
                Applied(:final settings) => [
                    _Note(
                      key: const Key('applied'),
                      icon: const Icon(Icons.check_circle_outline),
                      text: '${settings.gateway.label} is ready on '
                          '${settings.terminalId}.',
                    ),
                  ],
                ApplyFailed(:final message) => [
                    _Note(
                      key: const Key('apply-failed'),
                      icon: Icon(Icons.error_outline,
                          color: theme.colorScheme.error),
                      text: message,
                    ),
                  ],
              },
              const SizedBox(height: 16),
              FilledButton(
                key: const Key('apply'),
                onPressed: store.isApplying ? null : _apply,
                style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52)),
                child: const Text('Apply'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.text, super.key});

  final Widget icon;
  final String text;

  @override
  Widget build(BuildContext context) =>
      Card(child: ListTile(leading: icon, title: Text(text)));
}
