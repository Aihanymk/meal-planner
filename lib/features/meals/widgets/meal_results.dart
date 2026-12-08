import 'package:flutter/material.dart';

import '../../../core/routes.dart';
import '../meal.dart';
import 'meal_card.dart';
import 'meal_tile.dart';

class MealResults extends StatelessWidget {
  const MealResults({super.key, required this.meals});

  final List<MealSummary> meals;

  void _open(BuildContext context, MealSummary meal) =>
      Navigator.of(context).pushNamed(Routes.meal, arguments: meal);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 600) {
          return GridView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 240,
              childAspectRatio: 0.85,
            ),
            itemCount: meals.length,
            itemBuilder: (context, i) => MealCard(
              meal: meals[i],
              onTap: () => _open(context, meals[i]),
            ),
          );
        }
        return ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: meals.length,
          itemBuilder: (context, i) => MealTile(
            meal: meals[i],
            onTap: () => _open(context, meals[i]),
          ),
        );
      },
    );
  }
}
