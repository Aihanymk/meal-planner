import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import 'meal.dart';
import 'meal_detail_model.dart';
import 'widgets/ingredient_list.dart';
import 'widgets/meal_actions.dart';
import 'widgets/meal_image.dart';
import 'widgets/step_list.dart';

class MealDetailScreen extends StatelessWidget {
  const MealDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<MealDetailModel>();
    final Widget body;
    if (m.meal case final meal?) {
      body = _MealBody(meal: meal);
    } else if (m.error case final error?) {
      body = ErrorView(
        error: error,
        onRetry: m.load,
        onBack: () => Navigator.of(context).pop(),
      );
    } else {
      body = const LoadingView();
    }
    return Scaffold(
      appBar: AppBar(title: Text(m.summary.name)),
      body: body,
    );
  }
}

class _MealBody extends StatelessWidget {
  const _MealBody({required this.meal});

  final Meal meal;

  @override
  Widget build(BuildContext context) {
    final where = [meal.category, meal.area].whereType<String>().join(' · ');
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(
            aspectRatio: 4 / 3,
            child: MealImage(url: meal.thumb),
          ),
        ),
        const SizedBox(height: 12),
        if (where.isNotEmpty)
          Text(where, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 12),
        MealActions(meal: meal),
        const SizedBox(height: 16),
        IngredientList(ingredients: meal.ingredients),
      ],
    );
    final steps = StepList(steps: meal.steps);

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 600) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: header),
                const SizedBox(width: 24),
                Expanded(child: steps),
              ],
            ),
          );
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [header, const SizedBox(height: 16), steps],
        );
      },
    );
  }
}
