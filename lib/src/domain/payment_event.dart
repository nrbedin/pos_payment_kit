/// A message from the terminal while a payment runs.
///
/// Events come in real time from the native side, through the event
/// channel. It is a sealed class, so a `switch` over it must handle every
/// event type.
sealed class PaymentEvent {
  const PaymentEvent({required this.timestamp, this.orderId});

  /// When the native side sent the event.
  final DateTime timestamp;

  /// Order of the payment that sent the event.
  final String? orderId;
}

/// Text the terminal shows to the customer, such as "Insira ou aproxime o
/// cartão" on the simulated NovaPay terminal.
final class PaymentDisplayMessage extends PaymentEvent {
  /// Creates a display message event.
  const PaymentDisplayMessage({
    required this.message,
    required super.timestamp,
    super.orderId,
  });

  /// Text shown on the terminal.
  final String message;

  @override
  String toString() => 'PaymentDisplayMessage($message)';
}

/// The terminal started sending the payment to the gateway.
final class PaymentProcessingStarted extends PaymentEvent {
  /// Creates a processing started event.
  const PaymentProcessingStarted({required super.timestamp, super.orderId});

  @override
  String toString() => 'PaymentProcessingStarted()';
}

/// The terminal read the card.
final class PaymentCardRead extends PaymentEvent {
  /// Creates a card read event.
  const PaymentCardRead(
      {required super.timestamp, super.orderId, this.message});

  /// Extra text from the terminal, if any.
  final String? message;

  @override
  String toString() => 'PaymentCardRead($message)';
}

/// The payment finished. The result comes from `pay`.
final class PaymentFinished extends PaymentEvent {
  /// Creates a finished event.
  const PaymentFinished({required super.timestamp, super.orderId});

  @override
  String toString() => 'PaymentFinished()';
}
