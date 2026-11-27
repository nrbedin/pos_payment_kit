/// Language of the texts the terminal shows to the customer (for example
/// "Insira ou aproxime o cartão" or "Insert or tap the card").
///
/// It changes only the terminal display, not amounts, currency or codes.
/// [code] is the value sent over the platform channel (a BCP 47 tag).
enum TerminalLanguage {
  /// Brazilian Portuguese. The default.
  portugueseBrazil('pt-BR'),

  /// English.
  english('en');

  const TerminalLanguage(this.code);

  /// Value sent over the platform channel.
  final String code;
}
