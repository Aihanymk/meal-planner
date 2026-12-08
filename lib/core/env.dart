abstract final class Env {
  static const name = String.fromEnvironment('ENV', defaultValue: 'local');

  static const useFakes = bool.fromEnvironment('USE_FAKES');

  static const mealsHost = String.fromEnvironment(
    'MEALS_HOST',
    defaultValue: 'www.themealdb.com',
  );

  static const mealsPath = String.fromEnvironment(
    'MEALS_PATH',
    defaultValue: '/api/json/v1/1',
  );

  static const plansHost = String.fromEnvironment('PLANS_HOST');

  static const plansPath = String.fromEnvironment(
    'PLANS_PATH',
    defaultValue: '/api/v1',
  );

  static const authHost = String.fromEnvironment(
    'AUTH_HOST',
    defaultValue: 'dummyjson.com',
  );
}
