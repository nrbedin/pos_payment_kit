/// What a terminal message is about.
enum TerminalMessageKind {
  /// Text shown to the customer.
  display,

  /// The card was read.
  cardRead,

  /// The payment is being authorized.
  processing,

  /// The payment finished.
  finished,
}

/// A message from the terminal while a payment runs.
class TerminalMessage {
  /// Creates the message.
  const TerminalMessage({
    required this.kind,
    required this.time,
    this.text,
    this.orderId,
  });

  /// What it is about.
  final TerminalMessageKind kind;

  /// When the terminal sent it.
  final DateTime time;

  /// Text from the terminal, if any.
  final String? text;

  /// Order of the payment that sent it.
  final String? orderId;

  /// Text to show for this message.
  String get label =>
      text ??
      switch (kind) {
        TerminalMessageKind.display => '',
        TerminalMessageKind.cardRead => 'Card read',
        TerminalMessageKind.processing => 'Authorizing...',
        TerminalMessageKind.finished => 'Finished',
      };
}
