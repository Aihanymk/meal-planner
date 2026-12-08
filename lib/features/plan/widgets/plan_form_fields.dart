import 'package:flutter/material.dart';

import '../meal_slot.dart';
import '../plan_validators.dart';
import 'day_field.dart';

class PlanFormFields extends StatelessWidget {
  const PlanFormFields({
    super.key,
    required this.mealName,
    required this.day,
    required this.slot,
    required this.servings,
    required this.notes,
    required this.cooked,
    required this.onDay,
    required this.onSlot,
    required this.onCooked,
  });

  final String mealName;
  final DateTime? day;
  final MealSlot slot;
  final TextEditingController servings;
  final TextEditingController notes;

  final bool? cooked;
  final ValueChanged<DateTime> onDay;
  final ValueChanged<MealSlot> onSlot;
  final ValueChanged<bool> onCooked;

  static void _unfocus(BuildContext context) =>
      FocusScope.of(context).unfocus();

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);
    final isCooked = cooked;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(mealName, style: Theme.of(context).textTheme.titleLarge),
        gap,
        DayField(value: day, onPicked: onDay, validator: validateDay),
        gap,
        SegmentedButton<MealSlot>(
          segments: [
            for (final s in MealSlot.values)
              ButtonSegment(value: s, label: Text(s.label)),
          ],
          selected: {slot},
          onSelectionChanged: (set) => onSlot(set.first),
        ),
        gap,
        TextFormField(
          controller: servings,
          decoration: const InputDecoration(labelText: 'Servings'),
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          onTapOutside: (_) => _unfocus(context),
          validator: validateServings,
        ),
        gap,
        TextFormField(
          controller: notes,
          decoration: const InputDecoration(labelText: 'Notes (optional)'),
          maxLines: 3,
          minLines: 1,
          onTapOutside: (_) => _unfocus(context),
        ),
        if (isCooked != null)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Cooked'),
            value: isCooked,
            onChanged: onCooked,
          ),
      ],
    );
  }
}
