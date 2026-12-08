import '../../core/api/json_fields.dart';
import 'meal_slot.dart';

class PlanEntry {
  const PlanEntry({
    this.id,
    required this.mealId,
    required this.mealName,
    this.mealThumb,
    required this.date,
    required this.slot,
    required this.servings,
    this.notes,
    this.cooked = false,
  });

  factory PlanEntry.fromJson(Map<String, dynamic> json) => PlanEntry(
    id: json.field<String>('id'),
    mealId: json.field<String>('mealId'),
    mealName: json.field<String>('mealName'),
    mealThumb: json.optional<String>('mealThumb'),
    date: json.date('date'),
    slot: MealSlot.fromName(json.field<String>('slot')),
    servings: json.integer('servings'),
    notes: json.optional<String>('notes'),
    cooked: json.optional<bool>('cooked') ?? false,
  );

  final String? id;
  final String mealId;
  final String mealName;
  final String? mealThumb;

  final DateTime date;
  final MealSlot slot;
  final int servings;
  final String? notes;
  final bool cooked;

  Map<String, dynamic> toJson() => {
    'id': id,
    'mealId': mealId,
    'mealName': mealName,
    'mealThumb': mealThumb,
    'date': dayOnly(date).toIso8601String(),
    'slot': slot.name,
    'servings': servings,
    'notes': notes,
    'cooked': cooked,
  };

  PlanEntry copyWith({
    DateTime? date,
    MealSlot? slot,
    int? servings,
    String? notes,
    bool? cooked,
  }) => PlanEntry(
    id: id,
    mealId: mealId,
    mealName: mealName,
    mealThumb: mealThumb,
    date: date ?? this.date,
    slot: slot ?? this.slot,
    servings: servings ?? this.servings,
    notes: notes ?? this.notes,
    cooked: cooked ?? this.cooked,
  );

  static int byTime(PlanEntry a, PlanEntry b) {
    final day = dayOnly(a.date).compareTo(dayOnly(b.date));
    return day != 0 ? day : a.slot.index.compareTo(b.slot.index);
  }
}

DateTime dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);
