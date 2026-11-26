import 'package:flutter_test/flutter_test.dart';
import 'package:pos_payment_kit/pos_payment_kit.dart';
import 'package:pos_payment_kit/src/mappers/payment_event_mapper.dart';

void main() {
  const timestamp = 1764000000000;
  final time = DateTime.fromMillisecondsSinceEpoch(timestamp);

  PaymentEvent map(Map<Object?, Object?> value) =>
      PaymentEventMapper.fromMap(value);

  test('reads a display message with its order id and time', () {
    final event = map({
      'type': 'display',
      'message': 'Insert or tap the card',
      'orderId': 'order-1',
      'timestamp': timestamp,
    });

    expect(
      event,
      isA<PaymentDisplayMessage>()
          .having((e) => e.message, 'message', 'Insert or tap the card')
          .having((e) => e.orderId, 'orderId', 'order-1')
          .having((e) => e.timestamp, 'timestamp', time),
    );
  });

  test('reads processing, card read and finished events', () {
    expect(
      map({'type': 'processing', 'timestamp': timestamp}),
      isA<PaymentProcessingStarted>(),
    );
    expect(
      map({'type': 'cardRead', 'message': 'Chip', 'timestamp': timestamp}),
      isA<PaymentCardRead>().having((e) => e.message, 'message', 'Chip'),
    );
    expect(
      map({'type': 'finished', 'timestamp': timestamp}),
      isA<PaymentFinished>().having((e) => e.orderId, 'orderId', isNull),
    );
  });

  group('throws FormatException when', () {
    test('the type is unknown', () {
      expect(
        () => map({'type': 'beep', 'timestamp': timestamp}),
        throwsFormatException,
      );
    });

    test('the timestamp is missing', () {
      expect(() => map({'type': 'finished'}), throwsFormatException);
    });

    test('a display event has no message', () {
      expect(
        () => map({'type': 'display', 'timestamp': timestamp}),
        throwsFormatException,
      );
    });
  });
}
