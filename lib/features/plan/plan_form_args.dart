import '../meals/meal.dart';
import 'plan_entry.dart';

class PlanFormArgs {
  const PlanFormArgs.newFor(MealSummary this.meal) : entry = null;

  const PlanFormArgs.edit(PlanEntry this.entry) : meal = null;

  final MealSummary? meal;
  final PlanEntry? entry;
}
