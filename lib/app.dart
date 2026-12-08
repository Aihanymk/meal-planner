import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/routes.dart';
import 'features/auth/auth_model.dart';
import 'features/auth/login_screen.dart';
import 'features/home/home_screen.dart';
import 'features/meals/meal.dart';
import 'features/meals/meal_detail_model.dart';
import 'features/meals/meal_detail_screen.dart';
import 'features/meals/meals_repository.dart';
import 'features/plan/plan_form_args.dart';
import 'features/plan/plan_form_screen.dart';
import 'features/settings/about_screen.dart';
import 'features/settings/onboarding_screen.dart';
import 'features/settings/settings_model.dart';
import 'features/settings/settings_screen.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  final _navigator = GlobalKey<NavigatorState>();
  late final AuthModel _auth = context.read<AuthModel>();
  late final SettingsModel _settings = context.read<SettingsModel>();
  late String _shown = _target();

  @override
  void initState() {
    super.initState();
    _auth.addListener(_follow);
    _settings.addListener(_follow);
  }

  @override
  void dispose() {
    _auth.removeListener(_follow);
    _settings.removeListener(_follow);
    super.dispose();
  }

  String _target() {
    if (!_settings.onboarded) return Routes.onboarding;
    return _auth.signedIn ? Routes.home : Routes.login;
  }

  void _follow() {
    final target = _target();
    if (target == _shown) return;
    _shown = target;
    unawaited(
      _navigator.currentState?.pushNamedAndRemoveUntil(target, (_) => false),
    );
  }

  late final Widget _home = switch (_shown) {
    Routes.onboarding => const OnboardingScreen(),
    Routes.home => const HomeScreen(),
    _ => const LoginScreen(),
  };

  static Route<dynamic>? _route(RouteSettings settings) =>
      switch (settings.name) {
        Routes.onboarding => _page(settings, (_) => const OnboardingScreen()),
        Routes.login => _page(settings, (_) => const LoginScreen()),
        Routes.home => _page(settings, (_) => const HomeScreen()),
        Routes.meal => _page(
          settings,
          (context) => ChangeNotifierProvider(
            create: (_) {
              final model = MealDetailModel(
                context.read<MealsRepository>(),
                settings.arguments as MealSummary,
              );
              unawaited(model.load());
              return model;
            },
            child: const MealDetailScreen(),
          ),
        ),
        Routes.planForm => _page(
          settings,
          (_) => PlanFormScreen(args: settings.arguments as PlanFormArgs),
        ),
        Routes.settings => _page(settings, (_) => const SettingsScreen()),
        Routes.about => _page(settings, (_) => const AboutScreen()),
        _ => null,
      };

  static MaterialPageRoute<Object?> _page(
    RouteSettings settings,
    WidgetBuilder builder,
  ) => MaterialPageRoute<Object?>(settings: settings, builder: builder);

  @override
  Widget build(BuildContext context) {
    final dark = context.select((SettingsModel s) => s.dark);
    const seed = Color(0xFFE65100);
    return MaterialApp(
      title: 'Meal Planner',
      navigatorKey: _navigator,
      theme: ThemeData(colorSchemeSeed: seed),
      darkTheme: ThemeData(colorSchemeSeed: seed, brightness: Brightness.dark),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: _home,
      onGenerateRoute: _route,
    );
  }
}
