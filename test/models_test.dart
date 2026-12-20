import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_app/models/meal_detail.dart';

void main() {
  test('MealDetail parsira sostojki i youtube', () {
    final meal = MealDetail.fromJson({
      'idMeal': '52772',
      'strMeal': 'Teriyaki Chicken Casserole',
      'strInstructions': 'Preheat oven...',
      'strMealThumb': 'https://example.com/a.jpg',
      'strYoutube': 'https://www.youtube.com/watch?v=4aZr5hZXP_s',
      'strIngredient1': 'soy sauce',
      'strMeasure1': '3/4 cup',
      'strIngredient2': 'water',
      'strMeasure2': '1/2 cup',
      'strIngredient3': '',
      'strMeasure3': '',
      'strIngredient4': null,
      'strMeasure4': null,
    });

    expect(meal.ingredients.length, 2);
    expect(meal.ingredients.first.name, 'soy sauce');
    expect(meal.ingredients.first.measure, '3/4 cup');
    expect(meal.youtube, isNotNull);
  });
}
