import '../../core/api/api_exception.dart';
import 'meal.dart';
import 'meals_repository.dart';

class FakeMealsRepository implements MealsRepository {
  FakeMealsRepository({this.fail = false, this.delay = Duration.zero});

  final bool fail;
  final Duration delay;

  static const _categories = ['Breakfast', 'Chicken', 'Dessert', 'Vegetarian'];

  static const meals = <(String, Meal)>[
    (
      'Breakfast',
      Meal(
        id: '1',
        name: 'Oat porridge with apple',
        category: 'Breakfast',
        area: 'Kazakh',
        instructions: 'Bring the milk to a boil.\nAdd the oats and cook for 5 minutes.\nTop with the grated apple and honey.',
        ingredients: [
          Ingredient('Oats', '1 cup'),
          Ingredient('Milk', '2 cups'),
          Ingredient('Apple', '1'),
          Ingredient('Honey', '1 tbsp'),
        ],
      ),
    ),
    (
      'Breakfast',
      Meal(
        id: '2',
        name: 'Scrambled eggs on toast',
        category: 'Breakfast',
        area: 'British',
        instructions: 'Whisk the eggs with a pinch of salt.\nCook slowly in butter, stirring.\nServe on toast.',
        ingredients: [
          Ingredient('Eggs', '3'),
          Ingredient('Butter', '1 tbsp'),
          Ingredient('Bread', '2 slices'),
          Ingredient('Salt', 'pinch'),
        ],
      ),
    ),
    (
      'Chicken',
      Meal(
        id: '3',
        name: 'Chicken plov',
        category: 'Chicken',
        area: 'Uzbek',
        instructions: 'Fry the onion and carrot.\nAdd the chicken and brown it.\nAdd the rice and water, cover and cook for 25 minutes.',
        youtube: 'https://www.youtube.com/results?search_query=chicken+plov',
        ingredients: [
          Ingredient('Chicken', '500 g'),
          Ingredient('Rice', '2 cups'),
          Ingredient('Carrot', '2'),
          Ingredient('Onion', '1'),
          Ingredient('Salt', '1 tsp'),
        ],
      ),
    ),
    (
      'Chicken',
      Meal(
        id: '4',
        name: 'Chicken noodle soup',
        category: 'Chicken',
        area: 'American',
        instructions: 'Boil the chicken for 30 minutes.\nAdd the carrot and onion.\nAdd the noodles for the last 7 minutes.',
        ingredients: [
          Ingredient('Chicken', '300 g'),
          Ingredient('Noodles', '100 g'),
          Ingredient('Carrot', '1'),
          Ingredient('Onion', '1'),
        ],
      ),
    ),
    (
      'Dessert',
      Meal(
        id: '5',
        name: 'Baursak',
        category: 'Dessert',
        area: 'Kazakh',
        instructions: 'Mix the flour, milk, yeast, sugar and an egg.\nLet the dough rise for an hour.\nCut into squares and fry until golden.',
        ingredients: [
          Ingredient('Flour', '500 g'),
          Ingredient('Milk', '250 ml'),
          Ingredient('Eggs', '1'),
          Ingredient('Sugar', '2 tbsp'),
          Ingredient('Yeast', '7 g'),
        ],
      ),
    ),
    (
      'Vegetarian',
      Meal(
        id: '6',
        name: 'Spicy Arrabiata Penne',
        category: 'Vegetarian',
        area: 'Italian',
        instructions: 'Cook the penne.\nFry the garlic in olive oil, add the tomatoes and chilli.\nToss with the pasta and basil.',
        ingredients: [
          Ingredient('Penne rigate', '1 pound'),
          Ingredient('Olive oil', '1/4 cup'),
          Ingredient('Garlic', '3 cloves'),
          Ingredient('Chopped tomatoes', '1 tin'),
          Ingredient('Basil', '6 leaves'),
        ],
      ),
    ),
  ];

  Future<void> _wait() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
  }

  @override
  Future<List<String>> categories() async {
    await _wait();
    return _categories;
  }

  @override
  Future<MealsResult> browse({
    String query = '',
    required String category,
  }) async {
    await _wait();
    final q = query.trim().toLowerCase();
    return (
      items: [
        for (final (c, meal) in meals)
          if (q.isEmpty ? c == category : meal.name.toLowerCase().contains(q))
            meal.summary,
      ],
      fromCache: false,
      savedAt: null,
    );
  }

  @override
  Future<Meal> meal(String id) async {
    await _wait();
    for (final (_, meal) in meals) {
      if (meal.id == id) return meal;
    }
    throw const NotFoundException();
  }
}
