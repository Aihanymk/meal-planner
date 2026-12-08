import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'settings_model.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  static const _points = [
    (
      Icons.search,
      'Find a recipe',
      'Search hundreds of recipes or browse by category.',
    ),
    (
      Icons.event_available,
      'Plan your week',
      'Put a recipe on a day: breakfast, lunch or dinner.',
    ),
    (
      Icons.shopping_basket_outlined,
      'Shop once',
      'Get one list with everything the week needs.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 24),
            Text('Meal Planner', style: theme.textTheme.headlineMedium),
            const SizedBox(height: 8),
            const Text('Cook in the dorm without thinking about it every day.'),
            const SizedBox(height: 32),
            for (final (icon, title, text) in _points)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(icon, size: 32, color: theme.colorScheme.primary),
                title: Text(title),
                subtitle: Text(text),
              ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: () => context.read<SettingsModel>().finishOnboarding(),
              child: const Text('Start'),
            ),
          ],
        ),
      ),
    );
  }
}
