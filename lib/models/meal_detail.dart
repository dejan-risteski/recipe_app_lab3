class Ingredient {
  final String name;
  final String measure;
  Ingredient(this.name, this.measure);
}

class MealDetail {
  final String id;
  final String name;
  final String? category;
  final String? area;
  final String thumb;
  final String instructions;
  final String? youtube;
  final List<Ingredient> ingredients;

  MealDetail({
    required this.id,
    required this.name,
    this.category,
    this.area,
    required this.thumb,
    required this.instructions,
    this.youtube,
    required this.ingredients,
  });

  factory MealDetail.fromJson(Map<String, dynamic> json) {
    final ingredients = <Ingredient>[];
    for (var i = 1; i <= 20; i++) {
      final name = (json['strIngredient$i'] ?? '').toString().trim();
      final measure = (json['strMeasure$i'] ?? '').toString().trim();
      if (name.isNotEmpty) ingredients.add(Ingredient(name, measure));
    }
    final yt = (json['strYoutube'] ?? '').toString().trim();
    return MealDetail(
      id: json['idMeal'] ?? '',
      name: json['strMeal'] ?? '',
      category: json['strCategory'],
      area: json['strArea'],
      thumb: json['strMealThumb'] ?? '',
      instructions: json['strInstructions'] ?? '',
      youtube: yt.isEmpty ? null : yt,
      ingredients: ingredients,
    );
  }
}
