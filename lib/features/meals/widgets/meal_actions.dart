import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/routes.dart';
import '../../plan/plan_form_args.dart';
import '../meal.dart';
import '../meal_text.dart';

class MealActions extends StatelessWidget {
  const MealActions({super.key, required this.meal});

  final Meal meal;

  Future<void> _addToPlan(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = await Navigator.of(context).pushNamed<Object?>(
      Routes.planForm,
      arguments: PlanFormArgs.newFor(meal.summary),
    );
    if (saved == null) return;
    messenger.showSnackBar(
      SnackBar(content: Text('${meal.name} is in your week')),
    );
  }

  Future<void> _watch(BuildContext context, String link) async {
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(link),
        mode: LaunchMode.externalApplication,
      );
    } on PlatformException {
      opened = false;
    }
    if (!opened) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not open the video')),
      );
    }
  }

  Future<void> _copy(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: mealAsText(meal)));
    messenger.showSnackBar(const SnackBar(content: Text('Recipe copied')));
  }

  @override
  Widget build(BuildContext context) {
    final video = meal.youtube;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        FilledButton.icon(
          onPressed: () => _addToPlan(context),
          icon: const Icon(Icons.event_available),
          label: const Text('Add to my week'),
        ),
        if (video != null)
          OutlinedButton.icon(
            onPressed: () => unawaited(_watch(context, video)),
            icon: const Icon(Icons.play_circle_outline),
            label: const Text('Video'),
          ),
        OutlinedButton.icon(
          onPressed: () => _copy(context),
          icon: const Icon(Icons.copy),
          label: const Text('Copy'),
        ),
      ],
    );
  }
}
