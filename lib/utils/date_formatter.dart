String formatDate(dynamic value) {
  if (value == null) return "";

  final raw = value.toString().trim();
  if (raw.isEmpty) return "";

  final date = DateTime.tryParse(raw);
  if (date == null) return "";

  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');

  return "$day.$month.${date.year}";
}
