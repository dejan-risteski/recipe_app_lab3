import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/meal.dart';

class FavoritesService {
  final _col = FirebaseFirestore.instance.collection('favorites');

  /// Tek na omileni jadenja (se osvezuva avtomatski)
  Stream<List<Meal>> favoritesStream() {
    return _col.snapshots().map(
      (snap) => snap.docs.map((d) {
        final data = d.data();
        return Meal(
          id: d.id,
          name: data['name'] ?? '',
          thumb: data['thumb'] ?? '',
        );
      }).toList(),
    );
  }

  Future<void> add(Meal meal) => _col.doc(meal.id).set({
    'name': meal.name,
    'thumb': meal.thumb,
    'addedAt': FieldValue.serverTimestamp(),
  });

  Future<void> remove(String id) => _col.doc(id).delete();

  Future<void> toggle(Meal meal, {required bool isFavorite}) =>
      isFavorite ? remove(meal.id) : add(meal);
}
