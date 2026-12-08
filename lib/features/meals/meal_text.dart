import 'meal.dart';

String mealAsText(Meal meal) {
  final buffer = StringBuffer(meal.name);
  final where = [meal.category, meal.area].whereType<String>().join(' · ');
  if (where.isNotEmpty) buffer.write('\n$where');
  if (meal.ingredients.isNotEmpty) {
    buffer.write('\n\nIngredients:');
    for (final i in meal.ingredients) {
      buffer.write(
        i.measure.isEmpty ? '\n- ${i.name}' : '\n- ${i.measure} ${i.name}',
      );
    }
  }
  if (meal.steps.isNotEmpty) {
    buffer.write('\n\nSteps:');
    for (final (n, step) in meal.steps.indexed) {
      buffer.write('\n${n + 1}. $step');
    }
  }
  if (meal.youtube case final video?) buffer.write('\n\nVideo: $video');
  return buffer.toString();
}
