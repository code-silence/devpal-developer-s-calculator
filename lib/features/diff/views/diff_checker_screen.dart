import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/widgets/favourite_button.dart';

enum DiffType {
  unchanged,
  added,
  removed,
}

class DiffLine {
  final String text;
  final DiffType type;

  const DiffLine({
    required this.text,
    required this.type,
  });
}

class DiffCheckerScreen extends StatefulWidget {
  const DiffCheckerScreen({super.key});

  @override
  State<DiffCheckerScreen> createState() => _DiffCheckerScreenState();
}

class _DiffCheckerScreenState extends State<DiffCheckerScreen> {
  final _originalController = TextEditingController();
  final _modifiedController = TextEditingController();

  List<DiffLine> _diffLines = [];
  bool _hasCompared = false;

  @override
  void dispose() {
    _originalController.dispose();
    _modifiedController.dispose();
    super.dispose();
  }

  void _compare() {
    FocusScope.of(context).unfocus();

    final original = _originalController.text.split('\n');
    final modified = _modifiedController.text.split('\n');

    setState(() {
      _diffLines = _calculateDiff(original, modified);
      _hasCompared = true;
    });
  }

  List<DiffLine> _calculateDiff(
    List<String> original,
    List<String> modified,
  ) {
    final rows = original.length + 1;
    final columns = modified.length + 1;

    final dp = List.generate(
      rows,
      (_) => List<int>.filled(columns, 0),
    );

    for (var i = original.length - 1; i >= 0; i--) {
      for (var j = modified.length - 1; j >= 0; j--) {
        if (original[i] == modified[j]) {
          dp[i][j] = dp[i + 1][j + 1] + 1;
        } else {
          dp[i][j] = dp[i + 1][j] > dp[i][j + 1]
              ? dp[i + 1][j]
              : dp[i][j + 1];
        }
      }
    }

    final result = <DiffLine>[];

    var i = 0;
    var j = 0;

    while (i < original.length && j < modified.length) {
      if (original[i] == modified[j]) {
        result.add(
          DiffLine(
            text: original[i],
            type: DiffType.unchanged,
          ),
        );

        i++;
        j++;
      } else if (dp[i + 1][j] >= dp[i][j + 1]) {
        result.add(
          DiffLine(
            text: original[i],
            type: DiffType.removed,
          ),
        );

        i++;
      } else {
        result.add(
          DiffLine(
            text: modified[j],
            type: DiffType.added,
          ),
        );

        j++;
      }
    }

    while (i < original.length) {
      result.add(
        DiffLine(
          text: original[i],
          type: DiffType.removed,
        ),
      );

      i++;
    }

    while (j < modified.length) {
      result.add(
        DiffLine(
          text: modified[j],
          type: DiffType.added,
        ),
      );

      j++;
    }

    return result;
  }

  void _clear() {
    _originalController.clear();
    _modifiedController.clear();

    setState(() {
      _diffLines = [];
      _hasCompared = false;
    });
  }

  Future<void> _copyDiff() async {
    if (_diffLines.isEmpty) return;

    final buffer = StringBuffer();

    for (final line in _diffLines) {
      switch (line.type) {
        case DiffType.added:
          buffer.writeln('+ ${line.text}');
          break;

        case DiffType.removed:
          buffer.writeln('- ${line.text}');
          break;

        case DiffType.unchanged:
          buffer.writeln('  ${line.text}');
          break;
      }
    }

    await Clipboard.setData(
      ClipboardData(text: buffer.toString()),
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Diff copied to clipboard.'),
      ),
    );
  }

  int get _addedCount =>
      _diffLines.where((line) => line.type == DiffType.added).length;

  int get _removedCount =>
      _diffLines.where((line) => line.type == DiffType.removed).length;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Diff Checker'),
        actions: [
          FavoriteButton(
            toolId: 'diff_checker',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Compare Text',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  'Compare two text or code snippets and find what changed.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 24),

                _InputSection(
                  title: 'Original',
                  controller: _originalController,
                  hintText: 'Paste original text or code...',
                ),

                const SizedBox(height: 16),

                _InputSection(
                  title: 'Modified',
                  controller: _modifiedController,
                  hintText: 'Paste modified text or code...',
                ),

                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _clear,
                        icon: const Icon(Icons.clear_rounded),
                        label: const Text('Clear'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _compare,
                        icon: const Icon(Icons.compare_arrows_rounded),
                        label: const Text('Compare'),
                      ),
                    ),
                  ],
                ),

                if (_hasCompared) ...[
                  const SizedBox(height: 32),

                  Row(
                    children: [
                      Text(
                        'Changes',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      if (_addedCount > 0)
                        _ChangeBadge(
                          label: '+$_addedCount',
                          color: Colors.green,
                        ),
                      if (_addedCount > 0 && _removedCount > 0)
                        const SizedBox(width: 6),
                      if (_removedCount > 0)
                        _ChangeBadge(
                          label: '-$_removedCount',
                          color: Colors.red,
                        ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  if (_diffLines.isEmpty)
                    _NoChangesCard()
                  else
                    _DiffResult(
                      lines: _diffLines,
                    ),

                  if (_diffLines.isNotEmpty) ...[
                    const SizedBox(height: 12),

                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _copyDiff,
                        icon: const Icon(Icons.copy_rounded),
                        label: const Text('Copy Diff'),
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InputSection extends StatelessWidget {
  final String title;
  final String hintText;
  final TextEditingController controller;

  const _InputSection({
    required this.title,
    required this.hintText,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          minLines: 6,
          maxLines: 12,
          keyboardType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 13,
          ),
          decoration: InputDecoration(
            hintText: hintText,
            alignLabelWithHint: true,
            filled: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ],
    );
  }
}

class _ChangeBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _ChangeBadge({
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          fontFamily: 'monospace',
        ),
      ),
    );
  }
}

class _DiffResult extends StatelessWidget {
  final List<DiffLine> lines;

  const _DiffResult({
    required this.lines,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(
        maxHeight: 500,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1117),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.08),
        ),
      ),
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: lines.length,
        itemBuilder: (context, index) {
          final line = lines[index];

          final isAdded = line.type == DiffType.added;
          final isRemoved = line.type == DiffType.removed;

          final backgroundColor = isAdded
              ? Colors.green.withValues(alpha: 0.12)
              : isRemoved
                  ? Colors.red.withValues(alpha: 0.12)
                  : Colors.transparent;

          final prefix = isAdded
              ? '+'
              : isRemoved
                  ? '-'
                  : ' ';

          final textColor = isAdded
              ? Colors.green.shade300
              : isRemoved
                  ? Colors.red.shade300
                  : Colors.white70;

          return Container(
            width: double.infinity,
            color: backgroundColor,
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 5,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 20,
                  child: Text(
                    prefix,
                    style: TextStyle(
                      color: textColor,
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    line.text.isEmpty ? ' ' : line.text,
                    style: TextStyle(
                      color: textColor,
                      fontFamily: 'monospace',
                      fontSize: 12,
                    ),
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

class _NoChangesCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.green.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.green.withValues(alpha: 0.2),
        ),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.check_circle_outline_rounded,
            color: Colors.green,
            size: 34,
          ),
          SizedBox(height: 10),
          Text(
            'No differences found',
            style: TextStyle(
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Both texts are identical.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

