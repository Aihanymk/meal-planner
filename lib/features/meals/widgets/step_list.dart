import 'package:flutter/material.dart';

class StepList extends StatelessWidget {
  const StepList({super.key, required this.steps});

  final List<String> steps;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Steps', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        for (final (n, step) in steps.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 28, child: Text('${n + 1}.')),
                Expanded(child: Text(step)),
              ],
            ),
          ),
      ],
    );
  }
}
