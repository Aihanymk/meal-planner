import '../../core/api/json_field_exception.dart';

enum MealSlot {
  breakfast('Breakfast'),
  lunch('Lunch'),
  dinner('Dinner');

  const MealSlot(this.label);

  final String label;

  static MealSlot fromName(String name) => values.firstWhere(
    (s) => s.name == name,
    orElse: () =>
        throw JsonFieldException('slot', 'breakfast|lunch|dinner', name),
  );
}
