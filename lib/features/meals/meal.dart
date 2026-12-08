import '../../core/api/json_fields.dart';

class Ingredient {
  const Ingredient(this.name, this.measure);

  final String name;
  final String measure;
}

class MealSummary {
  const MealSummary({required this.id, required this.name, this.thumb});

  factory MealSummary.fromJson(Map<String, dynamic> json) => MealSummary(
    id: json.field<String>('idMeal'),
    name: json.field<String>('strMeal'),
    thumb: _text(json.optional<String>('strMealThumb')),
  );

  final String id;
  final String name;
  final String? thumb;

  Map<String, dynamic> toJson() => {
    'idMeal': id,
    'strMeal': name,
    'strMealThumb': thumb,
  };
}

class Meal {
  const Meal({
    required this.id,
    required this.name,
    this.thumb,
    this.category,
    this.area,
    this.instructions = '',
    this.youtube,
    this.ingredients = const [],
  });

  factory Meal.fromJson(Map<String, dynamic> json) => Meal(
    id: json.field<String>('idMeal'),
    name: json.field<String>('strMeal'),
    thumb: _text(json.optional<String>('strMealThumb')),
    category: _text(json.optional<String>('strCategory')),
    area: _text(json.optional<String>('strArea')),
    instructions: _text(json.optional<String>('strInstructions')) ?? '',
    youtube: _text(json.optional<String>('strYoutube')),
    ingredients: [
      for (var i = 1; i <= maxIngredients; i++)
        if (_text(json.optional<String>('strIngredient$i')) case final name?)
          Ingredient(name, _text(json.optional<String>('strMeasure$i')) ?? ''),
    ],
  );

  static const maxIngredients = 20;

  final String id;
  final String name;
  final String? thumb;
  final String? category;
  final String? area;
  final String instructions;
  final String? youtube;
  final List<Ingredient> ingredients;

  MealSummary get summary => MealSummary(id: id, name: name, thumb: thumb);

  List<String> get steps => [
    for (final line in instructions.split(RegExp(r'\r?\n')))
      if (line.trim().isNotEmpty) line.trim(),
  ];
}

String? _text(String? value) {
  final trimmed = value?.trim();
  return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
}
