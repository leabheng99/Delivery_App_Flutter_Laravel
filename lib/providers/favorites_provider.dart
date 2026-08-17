import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/food_model.dart';
import '../core/services/api_service.dart';

final favoriteFoodsProvider = StateNotifierProvider<FavoriteFoodsNotifier, AsyncValue<List<Food>>>((ref) {
  return FavoriteFoodsNotifier();
});

class FavoriteFoodsNotifier extends StateNotifier<AsyncValue<List<Food>>> {
  FavoriteFoodsNotifier() : super(const AsyncValue.loading()) {
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    try {
      state = const AsyncValue.loading();
      final favorites = await ApiService.getFavorites();
      state = AsyncValue.data(favorites);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> toggleFavorite(Food food) async {
    // Optimistic update
    final currentFavorites = state.value ?? [];
    final isCurrentlyFavorite = currentFavorites.any((f) => f.id == food.id);
    
    if (isCurrentlyFavorite) {
      state = AsyncValue.data(currentFavorites.where((f) => f.id != food.id).toList());
    } else {
      state = AsyncValue.data([...currentFavorites, food]);
    }

    try {
      final isNowFavorite = await ApiService.toggleFavorite(food.id);
      
      // Sync with server result if needed
      if (isNowFavorite && !isCurrentlyFavorite) {
        // Success
      } else if (!isNowFavorite && isCurrentlyFavorite) {
        // Success
      } else {
        // Server state differs from optimistic update, reload
        await loadFavorites();
      }
    } catch (e) {
      // Revert on error
      await loadFavorites();
    }
  }

  bool isFavorite(String foodId) {
    return state.value?.any((f) => f.id == foodId) ?? false;
  }
}
