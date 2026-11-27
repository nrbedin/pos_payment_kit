/// Formats [time] in the Brazilian format: `26/11/2026 14:05:09`.
String formatDateTime(DateTime time) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(time.day)}/${two(time.month)}/${time.year} '
      '${two(time.hour)}:${two(time.minute)}:${two(time.second)}';
}
