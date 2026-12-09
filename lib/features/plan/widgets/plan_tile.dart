import 'dart:io';

import 'package:flutter/material.dart';

import '../../meals/widgets/meal_image.dart';
import '../plan_entry.dart';

enum PlanAction { edit, delete }

class PlanTile extends StatelessWidget {
  const PlanTile({
    super.key,
    required this.entry,
    required this.busy,
    required this.onCooked,
    required this.onAction,
    this.photoPath,
  });

  final PlanEntry entry;
  final bool busy;
  final VoidCallback onCooked;
  final ValueChanged<PlanAction> onAction;
  final String? photoPath;

  Widget _leading() {
    final photo = photoPath;
    final thumb = MealImage(url: entry.mealThumb, size: 48);
    if (photo == null) return thumb;
    return Image.file(
      File(photo),
      width: 48,
      height: 48,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => thumb,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final notes = entry.notes;
    final serving = entry.servings == 1 ? 'serving' : 'servings';
    return ListTile(
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: _leading(),
      ),
      title: Text(
        entry.mealName,
        style: entry.cooked
            ? TextStyle(
                decoration: TextDecoration.lineThrough,
                color: scheme.outline,
              )
            : null,
      ),
      subtitle: Text(
        '${entry.slot.label} · ${entry.servings} $serving'
        '${notes == null ? '' : '\n$notes'}',
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (busy)
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            Checkbox(
              value: entry.cooked,
              semanticLabel: 'Cooked',
              onChanged: (_) => onCooked(),
            ),
          PopupMenuButton<PlanAction>(
            enabled: !busy,
            onSelected: onAction,
            itemBuilder: (_) => const [
              PopupMenuItem(value: PlanAction.edit, child: Text('Edit')),
              PopupMenuItem(value: PlanAction.delete, child: Text('Delete')),
            ],
          ),
        ],
      ),
    );
  }
}
