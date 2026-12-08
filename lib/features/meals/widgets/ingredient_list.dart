import 'package:flutter/material.dart';

import '../meal.dart';

class IngredientList extends StatelessWidget {
  const IngredientList({super.key, required this.ingredients});

  final List<Ingredient> ingredients;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Ingredients', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        for (final i in ingredients)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('•  '),
                Expanded(child: Text(i.name)),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    i.measure,
                    textAlign: TextAlign.end,
                    style: TextStyle(color: theme.colorScheme.outline),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
