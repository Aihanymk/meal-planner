import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/widgets/empty_view.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/stale_banner.dart';
import 'meals_model.dart';
import 'widgets/category_chips.dart';
import 'widgets/meal_results.dart';
import 'widgets/search_field.dart';

class MealsScreen extends StatelessWidget {
  const MealsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<MealsModel>();

    final Widget content;
    if (m.loading && m.items.isEmpty) {
      content = const LoadingView();
    } else if (m.error case final error?) {
      content = ErrorView(error: error, onRetry: m.retry);
    } else if (m.items.isEmpty) {
      content = EmptyView(
        icon: Icons.search_off,
        message: m.searching
            ? 'No recipe matches "${m.query}".'
            : 'No recipes in ${m.category}.',
        actionLabel: m.searching ? 'Clear the search' : 'Try again',
        onAction: m.searching ? () => m.search('') : m.load,
      );
    } else {
      content = RefreshIndicator(
        onRefresh: m.load,
        child: MealResults(meals: m.items),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipes'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.of(context).pushNamed(Routes.settings),
          ),
        ],
      ),
      body: Column(
        children: [
          SearchField(query: m.query, onSearch: m.search),
          CategoryChips(
            categories: m.categories,
            selected: m.searching ? null : m.category,
            onSelected: m.setCategory,
          ),
          if (m.fromCache) StaleBanner(savedAt: m.savedAt, onRetry: m.load),
          if (m.loading && m.items.isNotEmpty) const LinearProgressIndicator(),
          Expanded(child: content),
        ],
      ),
    );
  }
}
