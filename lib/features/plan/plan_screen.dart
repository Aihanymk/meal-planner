import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/routes.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/empty_view.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import 'day_format.dart';
import 'dish_photo_model.dart';
import 'plan_entry.dart';
import 'plan_form_args.dart';
import 'plan_model.dart';
import 'widgets/plan_tile.dart';

class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key, required this.onFindRecipe});

  final VoidCallback onFindRecipe;

  Future<void> _edit(BuildContext context, PlanEntry entry) async {
    await Navigator.of(
      context,
    ).pushNamed<Object?>(Routes.planForm, arguments: PlanFormArgs.edit(entry));
  }

  Future<void> _delete(BuildContext context, PlanEntry entry) async {
    final model = context.read<PlanModel>();
    final messenger = ScaffoldMessenger.of(context);
    final yes = await confirm(
      context,
      title: 'Remove from your week?',
      message: '${entry.mealName} (${entry.slot.label}) will be deleted.',
      yes: 'Delete',
    );
    if (!yes) return;
    try {
      await model.delete(entry);
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _cooked(BuildContext context, PlanEntry entry) async {
    final model = context.read<PlanModel>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      await model.toggleCooked(entry);
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = context.watch<PlanModel>();
    final photos = context.watch<DishPhotoModel>();
    final today = DateTime.now();

    final Widget content;
    if (m.loading && m.items.isEmpty) {
      content = const LoadingView();
    } else if (m.error case final error?) {
      content = ErrorView(error: error, onRetry: m.load);
    } else if (m.items.isEmpty) {
      content = EmptyView(
        icon: Icons.event_note_outlined,
        message: 'Your week is empty. Find a recipe and add it to a day.',
        actionLabel: 'Find a recipe',
        onAction: onFindRecipe,
      );
    } else {
      content = RefreshIndicator(
        onRefresh: m.load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            for (final (day, entries) in m.days) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Text(
                  formatDay(day, today: today),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              for (final entry in entries)
                PlanTile(
                  key: ValueKey(entry.id),
                  entry: entry,
                  busy: m.isBusy(entry.id ?? ''),
                  photoPath: photos.pathFor(entry.id),
                  onCooked: () => _cooked(context, entry),
                  onAction: (action) => switch (action) {
                    PlanAction.edit => _edit(context, entry),
                    PlanAction.delete => _delete(context, entry),
                  },
                ),
            ],
            const SizedBox(height: 24),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('My week')),
      body: content,
    );
  }
}
