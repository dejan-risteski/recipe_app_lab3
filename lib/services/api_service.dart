import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';
import '../models/meal_detail.dart';

class ApiService {
  static const _base = 'https://www.themealdb.com/api/json/v1/1';

  // Zaednicki helper: pravi GET i vrakja dekodiran JSON
  Future<Map<String, dynamic>> _get(String path) async {
    final res = await http.get(Uri.parse('$_base/$path'));
    if (res.statusCode != 200) {
      throw Exception('Greska pri vcituvanje (${res.statusCode})');
    }
    return json.decode(res.body) as Map<String, dynamic>;
  }

  // categories.php
  Future<List<Category>> fetchCategories() async {
    final data = await _get('categories.php');
    final list = (data['categories'] as List?) ?? [];
    return list.map((e) => Category.fromJson(e)).toList();
  }

  // filter.php?c={category}
  Future<List<Meal>> fetchMealsByCategory(String category) async {
    final data = await _get(
      'filter.php?c=${Uri.encodeQueryComponent(category)}',
    );
    final list = (data['meals'] as List?) ?? [];
    return list.map((e) => Meal.fromJson(e)).toList();
  }

  // search.php?s={query}, potoa filtrirano samo za izbranata kategorija
  Future<List<Meal>> searchMealsInCategory(
    String query,
    String category,
  ) async {
    final data = await _get('search.php?s=${Uri.encodeQueryComponent(query)}');
    final list = (data['meals'] as List?) ?? [];
    return list
        .map((e) => Meal.fromJson(e))
        .where((m) => m.category == category)
        .toList();
  }

  // lookup.php?i={id}
  Future<MealDetail?> fetchMealDetail(String id) async {
    final data = await _get('lookup.php?i=$id');
    final list = (data['meals'] as List?) ?? [];
    return list.isEmpty ? null : MealDetail.fromJson(list.first);
  }

  // random.php
  Future<MealDetail?> fetchRandomMeal() async {
    final data = await _get('random.php');
    final list = (data['meals'] as List?) ?? [];
    return list.isEmpty ? null : MealDetail.fromJson(list.first);
  }
}
