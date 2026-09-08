import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/snippet_model.dart';
import '../providers/snippets_provider.dart';

class SnippetsScreen extends ConsumerStatefulWidget {
  const SnippetsScreen({super.key});

  @override
  ConsumerState<SnippetsScreen> createState() => _SnippetsScreenState();
}

class _SnippetsScreenState extends ConsumerState<SnippetsScreen> {
  final _searchController = TextEditingController();

  String _searchQuery = '';
  String _selectedLanguage = 'All';
  bool _favoritesOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<SnippetModel> _filterSnippets(List<SnippetModel> snippets) {
    final query = _searchQuery.trim().toLowerCase();

    return snippets.where((snippet) {
      final matchesSearch =
          query.isEmpty ||
          snippet.title.toLowerCase().contains(query) ||
          snippet.code.toLowerCase().contains(query) ||
          snippet.language.toLowerCase().contains(query) ||
          snippet.tags.toLowerCase().contains(query);

      final matchesLanguage =
          _selectedLanguage == 'All' ||
          snippet.language == _selectedLanguage;

      final matchesFavorite =
          !_favoritesOnly || snippet.isFavorite;

      return matchesSearch &&
          matchesLanguage &&
          matchesFavorite;
    }).toList();
  }

  List<String> _languages(List<SnippetModel> snippets) {
    final languages = snippets
        .map((snippet) => snippet.language)
        .toSet()
        .toList();

    languages.sort();

    return ['All', ...languages];
  }

  Future<void> _deleteSnippet(SnippetModel snippet) async {
    if (snippet.id == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete snippet?'),
          content: Text(
            'Are you sure you want to delete "${snippet.title}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    await ref
        .read(snippetsProvider.notifier)
        .deleteSnippet(snippet.id!);
  }

  void _openSnippet(SnippetModel snippet) {
    context.push(
      '/tools/snippets/view',
      extra: snippet,
    );
  }

  void _editSnippet(SnippetModel snippet) {
    context.push(
      '/tools/snippets/edit',
      extra: snippet,
    );
  }

  @override
  Widget build(BuildContext context) {
    final snippetsAsync = ref.watch(snippetsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Snippet Manager'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/tools/snippets/new'),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Snippet'),
      ),
      body: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusScope.of(context).unfocus(),
          child: snippetsAsync.when(
            loading: () => const Center(
              child: CircularProgressIndicator(),
            ),
            error: (error, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Could not load snippets.\n$error',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            data: (snippets) {
              final languages = _languages(snippets);
              final filtered = _filterSnippets(snippets);

              return RefreshIndicator(
                onRefresh: () {
                  return ref
                      .read(snippetsProvider.notifier)
                      .refreshSnippets();
                },
                child: CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                        20,
                        16,
                        20,
                        0,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: _buildHeader(
                          context,
                          snippets.length,
                        ),
                      ),
                    ),

                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                        20,
                        20,
                        20,
                        0,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: _buildSearch(context),
                      ),
                    ),

                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                        20,
                        12,
                        20,
                        0,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: _buildFilters(
                          context,
                          languages,
                        ),
                      ),
                    ),

                    if (filtered.isEmpty)
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          20,
                          32,
                          20,
                          120,
                        ),
                        sliver: SliverToBoxAdapter(
                          child: _buildEmptyState(
                            context,
                            hasSnippets: snippets.isNotEmpty,
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          20,
                          24,
                          20,
                          120,
                        ),
                        sliver: SliverList.separated(
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final snippet = filtered[index];

                            return _SnippetCard(
                              snippet: snippet,

                              // Tap card = view snippet.
                              onTap: () {
                                _openSnippet(snippet);
                              },

                              // Edit menu = open editor.
                              onEdit: () {
                                _editSnippet(snippet);
                              },

                              onFavorite: () {
                                ref
                                    .read(
                                      snippetsProvider.notifier,
                                    )
                                    .toggleFavorite(snippet);
                              },

                              onDelete: () {
                                _deleteSnippet(snippet);
                              },
                            );
                          },
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    int count,
  ) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: const Color(0xFF00E5FF)
                .withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.code_rounded,
            color: Color(0xFF00E5FF),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                'Your Code Library',
                style:
                    theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$count ${count == 1 ? 'snippet' : 'snippets'} saved locally',
                style:
                    theme.textTheme.bodySmall?.copyWith(
                  color: theme
                      .colorScheme
                      .onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSearch(BuildContext context) {
    return TextField(
      controller: _searchController,
      onChanged: (value) {
        setState(() {
          _searchQuery = value;
        });
      },
      decoration: InputDecoration(
        hintText: 'Search snippets, code, tags...',
        prefixIcon: const Icon(
          Icons.search_rounded,
        ),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                tooltip: 'Clear search',
                onPressed: () {
                  _searchController.clear();

                  setState(() {
                    _searchQuery = '';
                  });
                },
                icon: const Icon(
                  Icons.clear_rounded,
                ),
              )
            : null,
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }

  Widget _buildFilters(
    BuildContext context,
    List<String> languages,
  ) {
    final theme = Theme.of(context);

    return SizedBox(
      height: 42,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          FilterChip(
            label: const Text('Favorites'),
            avatar: Icon(
              _favoritesOnly
                  ? Icons.star_rounded
                  : Icons.star_border_rounded,
              size: 18,
            ),
            selected: _favoritesOnly,
            onSelected: (value) {
              setState(() {
                _favoritesOnly = value;
              });
            },
          ),

          const SizedBox(width: 8),

          ...languages.map((language) {
            final selected =
                _selectedLanguage == language;

            return Padding(
              padding:
                  const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(language),
                selected: selected,
                onSelected: (_) {
                  setState(() {
                    _selectedLanguage = language;
                  });
                },
                selectedColor:
                    theme.colorScheme.primaryContainer,
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context, {
    required bool hasSnippets,
  }) {
    final theme = Theme.of(context);

    final filtered =
        _searchQuery.isNotEmpty ||
        _selectedLanguage != 'All' ||
        _favoritesOnly;

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: theme
            .colorScheme
            .surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(
            filtered
                ? Icons.search_off_rounded
                : Icons.code_off_rounded,
            size: 42,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 14),
          Text(
            filtered
                ? 'No matching snippets'
                : 'No snippets yet',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            filtered
                ? 'Try another search or filter.'
                : 'Save useful pieces of code here for quick access.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color:
                  theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (filtered) ...[
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () {
                _searchController.clear();

                setState(() {
                  _searchQuery = '';
                  _selectedLanguage = 'All';
                  _favoritesOnly = false;
                });
              },
              child: const Text('Clear Filters'),
            ),
          ],
        ],
      ),
    );
  }
}

class _SnippetCard extends StatelessWidget {
  final SnippetModel snippet;

  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onFavorite;
  final VoidCallback onDelete;

  const _SnippetCard({
    required this.snippet,
    required this.onTap,
    required this.onEdit,
    required this.onFavorite,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      snippet.title,
                      maxLines: 1,
                      overflow:
                          TextOverflow.ellipsis,
                      style: theme
                          .textTheme
                          .titleMedium
                          ?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),

                  IconButton(
                    tooltip: snippet.isFavorite
                        ? 'Remove favorite'
                        : 'Add favorite',
                    onPressed: onFavorite,
                    icon: Icon(
                      snippet.isFavorite
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      color: snippet.isFavorite
                          ? const Color(0xFFFFB703)
                          : colorScheme
                              .onSurfaceVariant,
                    ),
                  ),

                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') {
                        onEdit();
                      } else if (value == 'delete') {
                        onDelete();
                      }
                    },
                    itemBuilder: (context) =>
                        const [
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(
                              Icons.edit_outlined,
                            ),
                            SizedBox(width: 10),
                            Text('Edit'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_outline_rounded,
                            ),
                            SizedBox(width: 10),
                            Text('Delete'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 8),

              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme
                          .primaryContainer,
                      borderRadius:
                          BorderRadius.circular(7),
                    ),
                    child: Text(
                      snippet.language,
                      style: TextStyle(
                        color: colorScheme
                            .onPrimaryContainer,
                        fontSize: 11,
                        fontWeight:
                            FontWeight.w700,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),

                  if (snippet.tags
                      .trim()
                      .isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        snippet.tags,
                        maxLines: 1,
                        overflow:
                            TextOverflow.ellipsis,
                        style: theme
                            .textTheme
                            .bodySmall
                            ?.copyWith(
                          color: colorScheme
                              .onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 12),

              Container(
                width: double.infinity,
                constraints:
                    const BoxConstraints(
                  maxHeight: 110,
                ),
                padding:
                    const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color:
                      const Color(0xFF0D1117),
                  borderRadius:
                      BorderRadius.circular(10),
                ),
                child: Text(
                  snippet.code,
                  maxLines: 5,
                  overflow: TextOverflow.fade,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontFamily: 'monospace',
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}