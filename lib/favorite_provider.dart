import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoriteNotifier extends AsyncNotifier<List<String>> {
  @override
  Future<List<String>> build() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    return prefs.getStringList('favorite_recipes') ?? [];
  }

  Future<void> toggleFavorite(String id) async {
    List<String> currentFavoriteRecipes = state.asData?.value ?? [];

    List<String> updatedFavoriteRecipes;

    if (currentFavoriteRecipes.contains(id)) {
      updatedFavoriteRecipes = currentFavoriteRecipes
          .where((e) => e != id)
          .toList();
    } else {
      updatedFavoriteRecipes = [...currentFavoriteRecipes, id];
    }

    state = AsyncData(updatedFavoriteRecipes);

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setStringList('favorite_recipes', updatedFavoriteRecipes);
  }
}

final favoriteProvider = AsyncNotifierProvider<FavoriteNotifier, List<String>>(
  () {
    return FavoriteNotifier();
  },
);
