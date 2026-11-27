/// Formats [time] as `26/11/2026 14:05:09` ([brazilian], for Portuguese) or
/// `2026-11-26 14:05:09` (for English: ISO order, clear for any reader).
String formatDateTime(DateTime time, {bool brazilian = true}) {
  String two(int n) => n.toString().padLeft(2, '0');
  final clock = '${two(time.hour)}:${two(time.minute)}:${two(time.second)}';
  return brazilian
      ? '${two(time.day)}/${two(time.month)}/${time.year} $clock'
      : '${time.year}-${two(time.month)}-${two(time.day)} $clock';
}
