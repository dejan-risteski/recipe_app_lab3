import 'package:flutter/material.dart';

import '../models/category.dart';
import '../services/api_service.dart';
import '../widgets/category_card.dart';
import '../widgets/search_field.dart';
import 'meals_screen.dart';
import 'meal_detail_screen.dart';
import 'favorites_screen.dart';
import '../widgets/notification_sheet.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final _api = ApiService();
  late Future<List<Category>> _future;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _future = _api.fetchCategories(); // se povikuva samo ednas
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kategorii'),
        actions: [
          IconButton(
            tooltip: 'Omileni',
            icon: const Icon(Icons.favorite),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FavoritesScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Notifikacii',
            icon: const Icon(Icons.notifications),
            onPressed: () => showNotificationSheet(context),
          ),
        ],
      ),
      body: Column(
        children: [
          SearchField(
            hint: 'Prebaraj kategorii...',
            onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
          ),
          Expanded(
            child: FutureBuilder<List<Category>>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError) {
                  return Center(child: Text('Greska: ${snap.error}'));
                }
                final items = snap.data!
                    .where((c) => c.name.toLowerCase().contains(_query))
                    .toList();
                if (items.isEmpty) {
                  return const Center(child: Text('Nema rezultati'));
                }
                return ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (_, i) => CategoryCard(
                    category: items[i],
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MealsScreen(category: items[i].name),
                      ),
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
