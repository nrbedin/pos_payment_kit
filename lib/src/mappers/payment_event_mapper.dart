import '../domain/payment_event.dart';
import 'map_reader.dart';

/// Reads the maps sent by the event channel.
abstract final class PaymentEventMapper {
  /// Returns the event in [map]. Throws a [FormatException] when the map is
  /// not a valid event.
  static PaymentEvent fromMap(Map<Object?, Object?> map) {
    final type = map.requireField<String>('type');
    final timestamp =
        DateTime.fromMillisecondsSinceEpoch(map.requireField<int>('timestamp'));
    final orderId = map.optionalField<String>('orderId');
    return switch (type) {
      'display' => PaymentDisplayMessage(
          message: map.requireField<String>('message'),
          timestamp: timestamp,
          orderId: orderId,
        ),
      'processing' =>
        PaymentProcessingStarted(timestamp: timestamp, orderId: orderId),
      'cardRead' => PaymentCardRead(
          message: map.optionalField<String>('message'),
          timestamp: timestamp,
          orderId: orderId,
        ),
      'finished' => PaymentFinished(timestamp: timestamp, orderId: orderId),
      _ => throw FormatException('Unknown event type "$type"'),
    };
  }
}
