import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/features/auth/auth_model.dart';
import 'package:meal_planner/features/auth/fake_auth_repository.dart';
import 'package:meal_planner/features/meals/fake_meals_repository.dart';
import 'package:meal_planner/features/meals/meals_model.dart';
import 'package:meal_planner/features/settings/settings_model.dart';
import 'package:meal_planner/features/settings/settings_screen.dart';
import 'package:provider/provider.dart';

import '../../fakes/fake_secure_store.dart';
import '../../fakes/memory_key_value_store.dart';

void main() {
  late MemoryKeyValueStore store;
  late SettingsModel settings;
  late AuthModel auth;

  Future<void> pumpSettings(WidgetTester tester) async {
    store = MemoryKeyValueStore();
    settings = SettingsModel(store, onboarded: true);
    auth = AuthModel(FakeAuthRepository(), FakeSecureStore('t'), token: 't');
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: settings),
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider(
            create: (_) => MealsModel(FakeMealsRepository()),
          ),
        ],
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
  }

  testWidgets('dark mode: the switch changes the model and is saved', (
    tester,
  ) async {
    await pumpSettings(tester);

    await tester.tap(find.text('Dark mode'));
    await tester.pump();

    expect(settings.dark, isTrue);
    expect(store.values[SettingsModel.darkKey], isTrue);
  });

  testWidgets('sign out asks first; "Sign out" in the dialog signs out', (
    tester,
  ) async {
    await pumpSettings(tester);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Sign out?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
    await tester.pumpAndSettle();

    expect(auth.signedIn, isFalse);
  });
}
