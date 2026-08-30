import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/favourites_provider.dart';

class FavoriteButton extends ConsumerWidget {
  final String toolId;

  const FavoriteButton({super.key, required this.toolId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider);

    final isFavorite = favorites.value?.contains(toolId) ?? false;

    return IconButton(
      tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
      icon: Icon(isFavorite ? Icons.star : Icons.star_border),
      onPressed: () {
        ref.read(favoritesProvider.notifier).toggle(toolId);
      },
    );
  }
}
