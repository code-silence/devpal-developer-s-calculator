import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/snippet_database.dart';
import '../models/snippet_model.dart';

final snippetDatabaseProvider = Provider<SnippetDatabase>((ref) {
  return SnippetDatabase.instance;
});

final snippetsProvider =
    AsyncNotifierProvider<SnippetsNotifier, List<SnippetModel>>(
  SnippetsNotifier.new,
);

class SnippetsNotifier extends AsyncNotifier<List<SnippetModel>> {
  late final SnippetDatabase _database;

  @override
  Future<List<SnippetModel>> build() async {
    _database = ref.read(snippetDatabaseProvider);

    return _database.getSnippets();
  }

  Future<void> addSnippet(SnippetModel snippet) async {
    await _database.insertSnippet(snippet);
    await _reload();
  }

  Future<void> updateSnippet(SnippetModel snippet) async {
    await _database.updateSnippet(snippet);
    await _reload();
  }

  Future<void> deleteSnippet(int id) async {
    await _database.deleteSnippet(id);
    await _reload();
  }

  Future<void> toggleFavorite(SnippetModel snippet) async {
    await _database.toggleFavorite(
      snippet.id!,
      !snippet.isFavorite,
    );

    await _reload();
  }

  Future<void> refreshSnippets() async {
    await _reload();
  }

  Future<void> _reload() async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(
      () => _database.getSnippets(),
    );
  }
}
