import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/snippet_model.dart';
import '../providers/snippets_provider.dart';

class SnippetEditorScreen extends ConsumerStatefulWidget {
  final SnippetModel? snippet;

  const SnippetEditorScreen({super.key, this.snippet});

  bool get isEditing => snippet != null;

  @override
  ConsumerState<SnippetEditorScreen> createState() =>
      _SnippetEditorScreenState();
}

class _SnippetEditorScreenState extends ConsumerState<SnippetEditorScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _codeController;
  late final TextEditingController _tagsController;

  late String _selectedLanguage;

  bool _isSaving = false;

  // These are the languages we expose because they have
  static const List<String> supportedLanguages = [
    'CSS',
    'Dart',
    'Go',
    'HTML',
    'Java',
    'JavaScript',
    'JSON',
    'Kotlin',
    'Python',
    'Rust',
    'SQL',
    'Swift',
    'TypeScript',
    'YAML',
  ];

  @override
  void initState() {
    super.initState();

    final snippet = widget.snippet;

    _titleController = TextEditingController(text: snippet?.title ?? '');

    _codeController = TextEditingController(text: snippet?.code ?? '');

    _tagsController = TextEditingController(text: snippet?.tags ?? '');

    final savedLanguage = snippet?.language;

    _selectedLanguage =
        savedLanguage != null && supportedLanguages.contains(savedLanguage)
        ? savedLanguage
        : supportedLanguages.first;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _codeController.dispose();
    _tagsController.dispose();

    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();

    final title = _titleController.text.trim();
    final code = _codeController.text;

    if (title.isEmpty) {
      _showMessage('Please enter a snippet title.');
      return;
    }

    if (code.trim().isEmpty) {
      _showMessage('Please enter some code.');
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final now = DateTime.now();

      if (widget.isEditing) {
        final updatedSnippet = widget.snippet!.copyWith(
          title: title,
          code: code,
          language: _selectedLanguage,
          tags: _tagsController.text.trim(),
          updatedAt: now,
        );

        await ref.read(snippetsProvider.notifier).updateSnippet(updatedSnippet);
      } else {
        final newSnippet = SnippetModel(
          title: title,
          code: code,
          language: _selectedLanguage,
          tags: _tagsController.text.trim(),
          createdAt: now,
          updatedAt: now,
        );

        await ref.read(snippetsProvider.notifier).addSnippet(newSnippet);
      }

      if (!mounted) return;

      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;

      _showMessage('Could not save snippet.');
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Snippet' : 'New Snippet'),
        actions: [
          IconButton(
            tooltip: 'Save snippet',
            onPressed: _isSaving ? null : _save,
            icon: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () {
            FocusScope.of(context).unfocus();
          },
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Snippet Details',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 16),

                TextField(
                  controller: _titleController,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: 'Title',
                    hintText: 'e.g. Firebase Login',
                    prefixIcon: const Icon(Icons.title_rounded),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                _buildLanguageSelector(context),

                const SizedBox(height: 8),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                  ],
                ),

                const SizedBox(height: 14),

                TextField(
                  controller: _tagsController,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: 'Tags',
                    hintText: 'flutter, firebase, auth',
                    prefixIcon: const Icon(Icons.sell_outlined),
                    helperText: 'Separate multiple tags with commas.',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                Row(
                  children: [
                    Text(
                      'Code',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Text(
                        _selectedLanguage,
                        style: TextStyle(
                          color: colorScheme.onPrimaryContainer,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                _buildCodeEditor(context),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _isSaving ? null : _save,
                    icon: _isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save_rounded),
                    label: Text(
                      _isSaving
                          ? 'Saving...'
                          : widget.isEditing
                          ? 'Save Changes'
                          : 'Save Snippet',
                    ),
                  ),
                ),

                const SizedBox(height: 16),

              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageSelector(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: _selectedLanguage,
      decoration: InputDecoration(
        labelText: 'Language',
        prefixIcon: const Icon(Icons.code_rounded),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
      items: supportedLanguages.map((language) {
        return DropdownMenuItem<String>(value: language, child: Text(language));
      }).toList(),
      onChanged: _isSaving
          ? null
          : (value) {
              if (value == null) return;

              setState(() {
                _selectedLanguage = value;
              });
            },
    );
  }

  Widget _buildCodeEditor(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0D1117),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: TextField(
        controller: _codeController,
        minLines: 16,
        maxLines: 30,
        keyboardType: TextInputType.multiline,
        textInputAction: TextInputAction.newline,
        style: const TextStyle(
          color: Colors.white,
          fontFamily: 'monospace',
          fontSize: 13,
          height: 1.5,
        ),
        cursorColor: const Color(0xFF00E5FF),
        decoration: const InputDecoration(
          hintText: 'Paste or write your code here...',
          hintStyle: TextStyle(color: Color(0xFF64748B)),
          border: InputBorder.none,
          contentPadding: EdgeInsets.all(16),
        ),
      ),
    );
  }


}
