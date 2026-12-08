import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/empty_view.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import 'shopping_model.dart';
import 'widgets/shopping_tile.dart';

class ShoppingScreen extends StatelessWidget {
  const ShoppingScreen({super.key, required this.onPlanMeal});

  final VoidCallback onPlanMeal;

  Future<void> _clear(BuildContext context) async {
    final model = context.read<ShoppingModel>();
    final yes = await confirm(
      context,
      title: 'Untick everything?',
      message: 'Every item will be marked as not bought.',
      yes: 'Untick',
    );
    if (yes) await model.clearTicks();
  }

  @override
  Widget build(BuildContext context) {
    final m = context.watch<ShoppingModel>();

    final Widget content;
    if (m.loading && m.items.isEmpty) {
      content = const LoadingView();
    } else if (m.error case final error?) {
      content = ErrorView(error: error, onRetry: m.load);
    } else if (m.items.isEmpty) {
      content = EmptyView(
        icon: Icons.shopping_basket_outlined,
        message: 'Nothing to buy: plan a meal that is not cooked yet.',
        actionLabel: 'Plan a meal',
        onAction: onPlanMeal,
      );
    } else {
      content = RefreshIndicator(
        onRefresh: m.load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            if (m.missing > 0)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  '${m.missing} planned recipe(s) no longer exist and are not in this list.',
                ),
              ),
            for (final item in m.items)
              ShoppingTile(
                key: ValueKey(item.key),
                item: item,
                ticked: m.isTicked(item),
                onTap: () => m.toggle(item),
              ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          m.items.isEmpty ? 'Shopping list' : 'Shopping list · ${m.left} left',
        ),
        actions: [
          if (m.items.isNotEmpty)
            IconButton(
              tooltip: 'Untick everything',
              icon: const Icon(Icons.restart_alt),
              onPressed: () => _clear(context),
            ),
        ],
      ),
      body: content,
    );
  }
}
