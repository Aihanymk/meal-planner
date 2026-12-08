import 'package:flutter/material.dart';

import '../day_format.dart';

class DayField extends StatelessWidget {
  const DayField({
    super.key,
    required this.value,
    required this.onPicked,
    required this.validator,
  });

  final DateTime? value;
  final ValueChanged<DateTime> onPicked;
  final String? Function(DateTime?) validator;

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: value ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 1, 12, 31),
    );
    if (picked != null) onPicked(picked);
  }

  @override
  Widget build(BuildContext context) {
    final current = value;
    return TextFormField(
      key: ValueKey(current),
      initialValue: current == null ? '' : isoDay(current),
      readOnly: true,
      onTap: () => _pick(context),
      validator: (_) => validator(value),
      decoration: const InputDecoration(
        labelText: 'Day',
        suffixIcon: Icon(Icons.calendar_today),
      ),
    );
  }
}
