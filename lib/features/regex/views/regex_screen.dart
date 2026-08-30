import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/copy_button.dart';
import '../../../core/widgets/tool_action_button.dart';
import '../../../core/widgets/tool_page.dart';
import '../../../core/widgets/tool_section.dart';
import '../view_models/regex_view_model.dart';

class RegexScreen extends ConsumerStatefulWidget {
  const RegexScreen({super.key});

  @override
  ConsumerState<RegexScreen> createState() => _RegexScreenState();
}

class _RegexScreenState extends ConsumerState<RegexScreen> {
  final _patternController = TextEditingController();
  final _inputController = TextEditingController();
  final _replacementController = TextEditingController();

  bool _caseSensitive = true;
  bool _multiLine = false;

  @override
  void dispose() {
    _patternController.dispose();
    _inputController.dispose();
    _replacementController.dispose();
    super.dispose();
  }

  void _testRegex() {
    ref.read(regexViewModelProvider.notifier).test(
          pattern: _patternController.text,
          input: _inputController.text,
          replacement: _replacementController.text,
          caseSensitive: _caseSensitive,
          multiLine: _multiLine,
        );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(regexViewModelProvider);

    return ToolPage(
      title: 'Regex Tester',
      description:
          'Test regular expressions and inspect matches, groups, replacements and splits.',
            toolId: 'regex',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ToolSection(
            title: 'Pattern',
            child: TextField(
              controller: _patternController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: r'Example: ^[a-zA-Z0-9]+$',
              ),
            ),
          ),

          const SizedBox(height: 16),

          ToolSection(
            title: 'Test Text',
            child: TextField(
              controller: _inputController,
              maxLines: 7,
              minLines: 5,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Enter text to test...',
                alignLabelWithHint: true,
              ),
            ),
          ),

          const SizedBox(height: 12),

          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Case sensitive'),
            value: _caseSensitive,
            onChanged: (value) {
              setState(() {
                _caseSensitive = value;
              });
            },
          ),

          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Multiline'),
            value: _multiLine,
            onChanged: (value) {
              setState(() {
                _multiLine = value;
              });
            },
          ),

          const SizedBox(height: 8),

          ToolSection(
            title: 'Replacement',
            child: TextField(
              controller: _replacementController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Optional replacement text...',
              ),
            ),
          ),

          const SizedBox(height: 16),

          ToolActionButton(
            label: 'Test Regex',
            icon: Icons.search,
            onPressed: _testRegex,
          ),

          const SizedBox(height: 24),

          if (state.error != null)
            Text(
              state.error!,
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
              ),
            )
          else if (state.hasResult)
            _Results(state: state)
          else
            const ToolSection(
              title: 'Result',
              child: Text('Enter a pattern and test text.'),
            ),

          const SizedBox(height: 12),

          OutlinedButton.icon(
            onPressed: () {
              _patternController.clear();
              _inputController.clear();
              _replacementController.clear();

              ref.read(regexViewModelProvider.notifier).clear();
            },
            icon: const Icon(Icons.clear),
            label: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}

class _Results extends StatelessWidget {
  final RegexState state;

  const _Results({
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ToolSection(
          title: 'Match Result',
          child: Row(
            children: [
              Icon(
                state.hasMatch
                    ? Icons.check_circle
                    : Icons.cancel,
                color: state.hasMatch
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.error,
              ),
              const SizedBox(width: 8),
              Text(
                state.hasMatch
                    ? '${state.matchCount} match${state.matchCount == 1 ? '' : 'es'} found'
                    : 'No match found',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),

        if (state.matches.isNotEmpty) ...[
          const SizedBox(height: 16),
          ToolSection(
            title: 'Matches',
            child: Column(
              children: [
                for (var i = 0; i < state.matches.length; i++)
                  _CopyableValue(
                    label: 'Match ${i + 1}',
                    value: state.matches[i],
                  ),
              ],
            ),
          ),
        ],

        if (state.captureGroups.isNotEmpty) ...[
          const SizedBox(height: 16),
          ToolSection(
            title: 'Capture Groups',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < state.captureGroups.length; i++)
                  if (state.captureGroups[i].isNotEmpty) ...[
                    Text(
                      'Match ${i + 1}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (var j = 0;
                        j < state.captureGroups[i].length;
                        j++)
                      _CopyableValue(
                        label: 'Group ${j + 1}',
                        value: state.captureGroups[i][j],
                      ),
                    const SizedBox(height: 8),
                  ],
              ],
            ),
          ),
        ],

        const SizedBox(height: 16),

        ToolSection(
          title: 'Replace Result',
          child: _CopyableValue(
            label: 'Result',
            value: state.replaced,
          ),
        ),

        const SizedBox(height: 16),

        ToolSection(
          title: 'Split Result',
          child: Column(
            children: [
              for (var i = 0; i < state.split.length; i++)
                _CopyableValue(
                  label: 'Part ${i + 1}',
                  value: state.split[i],
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CopyableValue extends StatelessWidget {
  final String label;
  final String value;

  const _CopyableValue({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 4),
                SelectableText(value),
              ],
            ),
          ),
          const SizedBox(width: 8),
          CopyButton(text: value),
        ],
      ),
    );
  }
}