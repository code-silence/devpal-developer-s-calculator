import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syntax_highlight/syntax_highlight.dart';

import '../models/snippet_model.dart';
import '../providers/snippets_provider.dart';

class SnippetViewerScreen extends ConsumerStatefulWidget {
  final SnippetModel snippet;

  const SnippetViewerScreen({
    super.key,
    required this.snippet,
  });

  @override
  ConsumerState<SnippetViewerScreen> createState() =>
      _SnippetViewerScreenState();
}

class _SnippetViewerScreenState
    extends ConsumerState<SnippetViewerScreen> {
  Highlighter? _highlighter;
  bool _isLoading = true;

  // Languages supported by syntax_highlight.
  static const List<String> supportedLanguages = [
    'css',
    'dart',
    'go',
    'html',
    'java',
    'javascript',
    'json',
    'kotlin',
    'python',
    'rust',
    'sql',
    'swift',
    'typescript',
    'yaml',
  ];

  String? _getLanguageId(String language) {
    final value = language.trim().toLowerCase();

    if (supportedLanguages.contains(value)) {
      return value;
    }

    return null;
  }

  @override
  void initState() {
    super.initState();
    _initializeHighlighter();
  }

  Future<void> _initializeHighlighter() async {
    final language = _getLanguageId(widget.snippet.language);

    if (language == null) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
      return;
    }

    try {
      await Highlighter.initialize([
        language,
      ]);

      final theme = await HighlighterTheme.loadDarkTheme();

      _highlighter = Highlighter(
        language: language,
        theme: theme,
      );
    } catch (_) {
      _highlighter = null;
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _copyCode() async {
    await Clipboard.setData(
      ClipboardData(
        text: widget.snippet.code,
      ),
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Code copied to clipboard.'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _deleteSnippet() async {
    final id = widget.snippet.id;

    if (id == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete snippet?'),
          content: Text(
            'Are you sure you want to delete '
            '"${widget.snippet.title}"?',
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
        .deleteSnippet(id);

    if (!mounted) return;

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.snippet.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            tooltip: 'Copy code',
            onPressed: _copyCode,
            icon: const Icon(Icons.copy_rounded),
          ),

          IconButton(
            tooltip: widget.snippet.isFavorite
                ? 'Remove favorite'
                : 'Add favorite',
            onPressed: widget.snippet.id == null
                ? null
                : () {
                    ref
                        .read(snippetsProvider.notifier)
                        .toggleFavorite(widget.snippet);

                    setState(() {});
                  },
            icon: Icon(
              widget.snippet.isFavorite
                  ? Icons.star_rounded
                  : Icons.star_border_rounded,
              color: widget.snippet.isFavorite
                  ? const Color(0xFFFFB703)
                  : null,
            ),
          ),

          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'delete') {
                _deleteSnippet();
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline_rounded),
                    SizedBox(width: 10),
                    Text('Delete'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),

      body: SafeArea(
        child: Column(
          children: [
            _buildInfoBar(colorScheme),

            Expanded(
              child: _buildCodeViewer(),
            ),
          ],
        ),
      ),

      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            20,
            10,
            20,
            12,
          ),
          child: FilledButton.icon(
            onPressed: _copyCode,
            icon: const Icon(Icons.copy_rounded),
            label: const Text('Copy Code'),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoBar(ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        20,
        16,
        20,
        12,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              widget.snippet.language,
              style: TextStyle(
                color: colorScheme.onPrimaryContainer,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                fontFamily: 'monospace',
              ),
            ),
          ),

          const SizedBox(width: 10),

          if (widget.snippet.tags.trim().isNotEmpty)
            Expanded(
              child: Text(
                widget.snippet.tags,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCodeViewer() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(
        20,
        0,
        20,
        12,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1117),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.08),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: _highlighter != null
            ? Text.rich(
                _highlighter!.highlight(
                  widget.snippet.code,
                ),
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 13,
                  height: 1.55,
                ),
              )
            : SelectableText(
                widget.snippet.code,
                style: const TextStyle(
                  color: Color(0xFFE6EDF3),
                  fontFamily: 'monospace',
                  fontSize: 13,
                  height: 1.55,
                ),
              ),
      ),
    );
  }
}

