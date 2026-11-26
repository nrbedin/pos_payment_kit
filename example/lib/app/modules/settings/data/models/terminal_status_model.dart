import 'package:pos_payment_kit/pos_payment_kit.dart' as pos;

import '../../../../core/domain/terminal_settings.dart';
import '../../domain/entities/terminal_status_info.dart';

/// Terminal state as the plugin returned it, in a form that can be saved as
/// JSON.
class TerminalStatusModel {
  /// Creates the model.
  const TerminalStatusModel({
    required this.initialized,
    required this.busy,
    this.gateway,
  });

  /// Model of a plugin status.
  factory TerminalStatusModel.fromPlugin(pos.TerminalStatus status) =>
      TerminalStatusModel(
        initialized: status.initialized,
        busy: status.busy,
        gateway: status.gateway?.name,
      );

  /// Reads a model saved with [toJson].
  factory TerminalStatusModel.fromJson(Map<String, Object?> json) =>
      TerminalStatusModel(
        initialized: json['initialized']! as bool,
        busy: json['busy']! as bool,
        gateway: json['gateway'] as String?,
      );

  final bool initialized;
  final bool busy;

  /// Gateway name (`simPay`, `novaPay`).
  final String? gateway;

  Map<String, Object?> toJson() => {
        'initialized': initialized,
        'busy': busy,
        if (gateway != null) 'gateway': gateway,
      };

  /// Entity of this model.
  TerminalStatusInfo toEntity() => TerminalStatusInfo(
        initialized: initialized,
        busy: busy,
        gateway: gateway == null ? null : Gateway.values.asNameMap()[gateway],
      );
}
