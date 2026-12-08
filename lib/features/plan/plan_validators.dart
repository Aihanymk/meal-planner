const maxServings = 20;

String? validateServings(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return 'How many servings?';
  final number = int.tryParse(text);
  if (number == null) return 'A whole number';
  if (number < 1) return 'At least 1';
  if (number > maxServings) return 'At most $maxServings';
  return null;
}

String? validateDay(DateTime? value) => value == null ? 'Pick a day' : null;

int parseServings(String text) => int.tryParse(text.trim()) ?? 1;
