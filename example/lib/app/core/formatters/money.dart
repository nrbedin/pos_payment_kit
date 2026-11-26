/// Formats cents as Brazilian reais in English notation: `R$ 1,234.56`.
String formatCents(int cents) {
  final sign = cents < 0 ? '-' : '';
  final absolute = cents.abs();
  final whole = (absolute ~/ 100).toString();
  final fraction = (absolute % 100).toString().padLeft(2, '0');
  final grouped = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) grouped.write(',');
    grouped.write(whole[i]);
  }
  return '${sign}R\$ $grouped.$fraction';
}

/// Reads an amount typed by the operator, such as `25.90`, `25,90` or `25`,
/// and returns it in cents. Returns null when the text is not an amount.
int? parseAmountToCents(String text) {
  final clean = text.trim().replaceAll('R\$', '').trim().replaceAll(',', '.');
  final match = RegExp(r'^(\d{1,9})(?:\.(\d{1,2}))?$').firstMatch(clean);
  if (match == null) return null;
  final whole = int.parse(match.group(1)!);
  final fraction = (match.group(2) ?? '').padRight(2, '0');
  return whole * 100 + int.parse(fraction);
}
