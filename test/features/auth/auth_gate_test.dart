import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/app.dart';
import 'package:meal_planner/features/auth/auth_model.dart';
import 'package:meal_planner/features/auth/fake_auth_repository.dart';
import 'package:meal_planner/features/auth/login_screen.dart';
import 'package:meal_planner/features/home/home_screen.dart';
import 'package:meal_planner/features/meals/fake_meals_repository.dart';
import 'package:meal_planner/features/meals/meals_model.dart';
import 'package:meal_planner/features/meals/meals_repository.dart';
import 'package:meal_planner/features/plan/dish_photo_model.dart';
import 'package:meal_planner/features/plan/fake_plan_repository.dart';
import 'package:meal_planner/features/plan/plan_model.dart';
import 'package:meal_planner/features/settings/onboarding_screen.dart';
import 'package:meal_planner/features/settings/settings_model.dart';
import 'package:meal_planner/features/shopping/shopping_model.dart';
import 'package:provider/provider.dart';

import '../../fakes/fake_secure_store.dart';
import '../../fakes/memory_dish_photos.dart';
import '../../fakes/memory_key_value_store.dart';

Future<AuthModel> pumpApp(
  WidgetTester tester, {
  required bool onboarded,
}) async {
  final store = MemoryKeyValueStore();
  final settings = SettingsModel(store, onboarded: onboarded);
  final auth = AuthModel(
    FakeAuthRepository(delay: Duration.zero),
    FakeSecureStore(),
  );
  final meals = FakeMealsRepository();
  final plan = PlanModel(FakePlanRepository(), onUnauthorized: auth.expire);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<MealsRepository>.value(value: meals),
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider(create: (_) => MealsModel(meals)),
        ChangeNotifierProvider.value(value: plan),
        ChangeNotifierProvider(
          create: (_) => DishPhotoModel(plan, MemoryDishPhotos()),
        ),
        ChangeNotifierProvider(
          create: (_) => ShoppingModel(plan, meals, store),
        ),
      ],
      child: const App(),
    ),
  );
  return auth;
}

void main() {
  testWidgets('first launch: onboarding → Start → login', (tester) async {
    await pumpApp(tester, onboarded: false);
    expect(find.byType(OnboardingScreen), findsOneWidget);

    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('the gate: sign in → home; a 401 → back to login', (
    tester,
  ) async {
    final auth = await pumpApp(tester, onboarded: true);
    expect(find.byType(LoginScreen), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'aihanym');
    await tester.enterText(find.byType(TextFormField).at(1), 'password');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Recipes'), findsWidgets);

    await auth.expire();
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.textContaining('session has ended'), findsOneWidget);
  });
}
