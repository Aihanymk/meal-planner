import 'package:flutter/material.dart';

import '../meal.dart';
import 'meal_image.dart';

class MealTile extends StatelessWidget {
  const MealTile({super.key, required this.meal, required this.onTap});

  final MealSummary meal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: MealImage(url: meal.thumb, size: 56),
      ),
      title: Text(meal.name),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
