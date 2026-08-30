import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/favorites_repository.dart';

final favoritesRepositoryProvider =
    Provider<FavoritesRepository>((ref) {
  return FavoritesRepository();
});

final favoritesProvider =
    AsyncNotifierProvider<FavoritesNotifier, List<String>>(
  FavoritesNotifier.new,
);

class FavoritesNotifier
    extends AsyncNotifier<List<String>> {
  @override
  Future<List<String>> build() async {
    return ref
        .read(favoritesRepositoryProvider)
        .getFavorites();
  }

  Future<void> toggle(String toolId) async {
    final repository =
        ref.read(favoritesRepositoryProvider);

    await repository.toggleFavorite(toolId);

    state = AsyncData(
      await repository.getFavorites(),
    );
  }

  bool isFavorite(String toolId) {
    return state.value?.contains(toolId) ?? false;
  }
}