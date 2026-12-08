import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/features/settings/settings_model.dart';

import '../../fakes/memory_key_value_store.dart';

void main() {
  group('SettingsModel', () {
    test('a new install: light, no category, onboarding not seen', () async {
      final settings = await SettingsModel.load(MemoryKeyValueStore());

      expect(settings.dark, isFalse);
      expect(settings.defaultCategory, isNull);
      expect(settings.onboarded, isFalse);
    });

    test(
      'values survive a restart (a new model from the same store)',
      () async {
        final store = MemoryKeyValueStore();
        final first = await SettingsModel.load(store);

        await first.setDark(true);
        await first.setDefaultCategory('Dessert');
        await first.finishOnboarding();
        final second = await SettingsModel.load(store);

        expect(second.dark, isTrue);
        expect(second.defaultCategory, 'Dessert');
        expect(second.onboarded, isTrue);
      },
    );
  });
}
