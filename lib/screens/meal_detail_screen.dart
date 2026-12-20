import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/meal_detail.dart';
import '../services/api_service.dart';

class MealDetailScreen extends StatefulWidget {
  final String? mealId;
  final bool random;

  const MealDetailScreen({super.key, this.mealId, this.random = false})
    : assert(mealId != null || random);

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final _api = ApiService();
  late Future<MealDetail?> _future;

  Future<MealDetail?> _load() => widget.random
      ? _api.fetchRandomMeal()
      : _api.fetchMealDetail(widget.mealId!);

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<void> _openYoutube(String url) async {
    final ok = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ne moze da se otvori linkot')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.random ? 'Recept na denot' : 'Recept'),
        actions: [
          if (widget.random)
            IconButton(
              tooltip: 'Drug random recept',
              icon: const Icon(Icons.refresh),
              onPressed: () => setState(() => _future = _load()),
            ),
        ],
      ),
      body: FutureBuilder<MealDetail?>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('Greska: ${snap.error}'));
          }
          final meal = snap.data;
          if (meal == null) {
            return const Center(child: Text('Receptot ne e pronajden'));
          }
          final theme = Theme.of(context);

          return SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.network(
                  meal.thumb,
                  width: double.infinity,
                  height: 260,
                  fit: BoxFit.cover,
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(meal.name, style: theme.textTheme.headlineSmall),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          if (meal.category != null)
                            Chip(label: Text(meal.category!)),
                          if (meal.area != null) Chip(label: Text(meal.area!)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text('Sostojki', style: theme.textTheme.titleLarge),
                      const SizedBox(height: 8),
                      ...meal.ingredients.map(
                        (i) => ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.check_circle_outline),
                          title: Text(i.name),
                          trailing: Text(i.measure),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text('Instrukcii', style: theme.textTheme.titleLarge),
                      const SizedBox(height: 8),
                      Text(
                        meal.instructions,
                        style: theme.textTheme.bodyMedium,
                      ),
                      if (meal.youtube != null) ...[
                        const SizedBox(height: 20),
                        FilledButton.icon(
                          onPressed: () => _openYoutube(meal.youtube!),
                          icon: const Icon(Icons.play_circle_fill),
                          label: const Text('Gledaj na YouTube'),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
