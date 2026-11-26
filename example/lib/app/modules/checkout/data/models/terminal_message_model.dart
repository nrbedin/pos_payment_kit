import 'package:pos_payment_kit/pos_payment_kit.dart' as pos;

import '../../domain/entities/terminal_message.dart';

/// A terminal event as the plugin sent it, in a form that can be saved as
/// JSON.
class TerminalMessageModel {
  /// Creates the model.
  const TerminalMessageModel({
    required this.kind,
    required this.timestamp,
    this.text,
    this.orderId,
  });

  /// Model of a plugin event.
  factory TerminalMessageModel.fromPlugin(pos.PaymentEvent event) {
    final (kind, text) = switch (event) {
      pos.PaymentDisplayMessage(:final message) => ('display', message),
      pos.PaymentCardRead(:final message) => ('cardRead', message),
      pos.PaymentProcessingStarted() => ('processing', null),
      pos.PaymentFinished() => ('finished', null),
    };
    return TerminalMessageModel(
      kind: kind,
      text: text,
      orderId: event.orderId,
      timestamp: event.timestamp.millisecondsSinceEpoch,
    );
  }

  /// Reads a model saved with [toJson].
  factory TerminalMessageModel.fromJson(Map<String, Object?> json) =>
      TerminalMessageModel(
        kind: json['kind']! as String,
        timestamp: json['timestamp']! as int,
        text: json['text'] as String?,
        orderId: json['orderId'] as String?,
      );

  /// [TerminalMessageKind] name.
  final String kind;

  /// Milliseconds since the epoch.
  final int timestamp;
  final String? text;
  final String? orderId;

  Map<String, Object?> toJson() => {
        'kind': kind,
        'timestamp': timestamp,
        if (text != null) 'text': text,
        if (orderId != null) 'orderId': orderId,
      };

  /// Entity of this model.
  TerminalMessage toEntity() => TerminalMessage(
        kind: TerminalMessageKind.values.byName(kind),
        time: DateTime.fromMillisecondsSinceEpoch(timestamp),
        text: text,
        orderId: orderId,
      );
}
