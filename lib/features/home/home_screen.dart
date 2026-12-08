import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../meals/meals_model.dart';
import '../meals/meals_screen.dart';
import '../plan/plan_model.dart';
import '../plan/plan_screen.dart';
import '../shopping/shopping_screen.dart';
import 'widgets/count_badge_icon.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadOnce());
  }

  void _loadOnce() {
    if (!mounted) return;
    unawaited(context.read<MealsModel>().start());
    final plan = context.read<PlanModel>();
    if (plan.items.isEmpty && !plan.loading) unawaited(plan.load());
  }

  void _show(int tab) => setState(() => _tab = tab);

  @override
  Widget build(BuildContext context) {
    final toCook = context.select((PlanModel m) => m.toCook);
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          const MealsScreen(),
          PlanScreen(onFindRecipe: () => _show(0)),
          ShoppingScreen(onPlanMeal: () => _show(0)),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: _show,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.restaurant_menu),
            label: 'Recipes',
          ),
          NavigationDestination(
            icon: CountBadgeIcon(
              count: toCook,
              icon: Icons.event_note_outlined,
            ),
            selectedIcon: CountBadgeIcon(count: toCook, icon: Icons.event_note),
            label: 'My week',
          ),
          const NavigationDestination(
            icon: Icon(Icons.shopping_basket_outlined),
            selectedIcon: Icon(Icons.shopping_basket),
            label: 'Shopping',
          ),
        ],
      ),
    );
  }
}
