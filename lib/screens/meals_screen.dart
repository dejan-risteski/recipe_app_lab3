import 'dart:async';

import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/api_service.dart';
import '../widgets/meal_card.dart';
import '../widgets/search_field.dart';
import 'meal_detail_screen.dart';
import '../services/favorites_service.dart';
import 'favorites_screen.dart';

class MealsScreen extends StatefulWidget {
  final String category;
  const MealsScreen({super.key, required this.category});

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  final _api = ApiService();
  late Future<List<Meal>> _future;
  Timer? _debounce;

  final _favs = FavoritesService();
  StreamSubscription<List<Meal>>? _favSub;
  Set<String> _favIds = {};

  @override
  void initState() {
    super.initState();
    _future = _api.fetchMealsByCategory(widget.category);
    _favSub = _favs.favoritesStream().listen(
      (list) => setState(() => _favIds = list.map((m) => m.id).toSet()),
      onError: (_) {},
    );
  }

  void _onSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      final q = value.trim();
      setState(() {
        _future = q.isEmpty
            ? _api.fetchMealsByCategory(widget.category)
            : _api.searchMealsInCategory(q, widget.category);
      });
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _favSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category),
        actions: [
          IconButton(
            tooltip: 'Omileni',
            icon: const Icon(Icons.favorite),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FavoritesScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SearchField(hint: 'Prebaraj jadenja...', onChanged: _onSearch),
          Expanded(
            child: FutureBuilder<List<Meal>>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError) {
                  return Center(child: Text('Greska: ${snap.error}'));
                }
                final meals = snap.data!;
                if (meals.isEmpty) {
                  return const Center(child: Text('Nema pronajdeni jadenja'));
                }
                return GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: meals.length,
                  itemBuilder: (_, i) => MealCard(
                    meal: meals[i],
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MealDetailScreen(mealId: meals[i].id),
                      ),
                    ),
                    isFavorite: _favIds.contains(meals[i].id),
                    onFavoriteTap: () => _favs.toggle(
                      meals[i],
                      isFavorite: _favIds.contains(meals[i].id),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
