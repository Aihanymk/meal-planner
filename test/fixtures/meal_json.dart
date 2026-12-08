import 'dart:convert';

Map<String, dynamic> plovJson() => {
  'idMeal': '52771',
  'strMeal': 'Chicken plov',
  'strMealAlternate': null,
  'strCategory': 'Chicken',
  'strArea': 'Uzbek',
  'strInstructions': 'Fry the onion.\r\nAdd the rice.\r\n\r\nCook 25 minutes.',
  'strMealThumb': 'https://www.themealdb.com/images/media/meals/plov.jpg',
  'strTags': null,
  'strYoutube': 'https://www.youtube.com/watch?v=abc',
  'strIngredient1': 'Chicken',
  'strIngredient2': 'Rice',
  'strIngredient3': ' Onion ',
  'strIngredient4': '',
  'strIngredient5': null,
  'strMeasure1': '500 g',
  'strMeasure2': '2 cups (≈ 600 ₸)',
  'strMeasure3': '',
  'strMeasure4': '',
  'strMeasure5': null,
  'strSource': null,
};

String mealsBody(List<Map<String, dynamic>>? meals) =>
    jsonEncode({'meals': meals});
