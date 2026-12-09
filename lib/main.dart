import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/storage/key_value_store.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_model.dart';
import 'features/auth/auth_repository.dart';
import 'features/auth/fake_auth_repository.dart';
import 'features/auth/http_auth_repository.dart';
import 'features/meals/fake_meals_repository.dart';
import 'features/meals/file_meals_cache.dart';
import 'features/meals/http_meals_repository.dart';
import 'features/meals/meals_model.dart';
import 'features/meals/meals_repository.dart';
import 'features/plan/dish_photo_model.dart';
import 'features/plan/dish_photos.dart';
import 'features/plan/fake_plan_repository.dart';
import 'features/plan/http_plan_repository.dart';
import 'features/plan/plan_model.dart';
import 'features/plan/plan_repository.dart';
import 'features/settings/settings_model.dart';
import 'features/shopping/shopping_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final store = PrefsKeyValueStore();
  final settings = await SettingsModel.load(store);
  final secure = SecureStore();
  final token = await secure.readToken();

  final AuthRepository authRepo;
  final MealsRepository meals;
  final PlanRepository plans;
  if (Env.useFakes) {
    authRepo = FakeAuthRepository();
    meals = FakeMealsRepository();
    plans = FakePlanRepository();
  } else {
    final client = ApiClient.defaultHttpClient();
    authRepo = HttpAuthRepository(
      ApiClient(client, host: Env.authHost, store: secure, sendToken: false),
    );
    meals = HttpMealsRepository(
      ApiClient(client, host: Env.mealsHost, store: secure, sendToken: false),
      FileMealsCache(),
      basePath: Env.mealsPath,
    );
    plans = HttpPlanRepository(
      ApiClient(client, host: Env.plansHost, store: secure),
      basePath: Env.plansPath,
    );
  }

  final auth = AuthModel(authRepo, secure, token: token);
  final plan = PlanModel(plans, onUnauthorized: auth.expire);

  runApp(
    MultiProvider(
      providers: [
        Provider<MealsRepository>.value(value: meals),
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider(
          create: (_) => MealsModel(meals, category: settings.defaultCategory),
        ),
        ChangeNotifierProvider.value(value: plan),
        ChangeNotifierProvider(
          create: (_) => DishPhotoModel(plan, FileDishPhotos(store)),
        ),
        ChangeNotifierProvider(
          create: (_) => ShoppingModel(plan, meals, store),
        ),
      ],
      child: const App(),
    ),
  );
}
