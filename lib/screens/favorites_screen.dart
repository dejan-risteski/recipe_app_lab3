import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/favorites_service.dart';
import '../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = FavoritesService();

    return Scaffold(
      appBar: AppBar(title: const Text('Omileni recepti')),
      body: StreamBuilder<List<Meal>>(
        stream: service.favoritesStream(),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('Greska: ${snap.error}'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final meals = snap.data!;
          if (meals.isEmpty) {
            return const Center(child: Text('Seuste nemas omileni recepti'));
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
              isFavorite: true,
              onFavoriteTap: () => service.toggle(meals[i], isFavorite: true),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MealDetailScreen(mealId: meals[i].id),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
