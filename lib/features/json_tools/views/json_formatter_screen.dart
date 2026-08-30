import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/copy_button.dart';
import '../../../core/widgets/tool_action_button.dart';
import '../../../core/widgets/tool_page.dart';
import '../../../core/widgets/tool_section.dart';
import '../view_models/json_formatter_view_model.dart';

class JsonFormatterScreen extends ConsumerStatefulWidget {
  const JsonFormatterScreen({super.key});

  @override
  ConsumerState<JsonFormatterScreen> createState() =>
      _JsonFormatterScreenState();
}

class _JsonFormatterScreenState
    extends ConsumerState<JsonFormatterScreen> {
  final TextEditingController _inputController = TextEditingController();

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(jsonFormatterViewModelProvider);

    return ToolPage(
      title: 'JSON Formatter',
      description: 'Format, validate, and minify JSON.',
      toolId: 'json_formatter',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ToolSection(
            title: 'Input',
            child: TextField(
              controller: _inputController,
              maxLines: 10,
              minLines: 5,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: '{"name":"Arnob","age":22}',
                alignLabelWithHint: true,
              ),
            ),
          ),

          const SizedBox(height: 16),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ToolActionButton(
                label: 'Format',
                icon: Icons.format_align_left,
                onPressed: () {
                  ref
                      .read(jsonFormatterViewModelProvider.notifier)
                      .format(_inputController.text);
                },
              ),
              OutlinedButton.icon(
                onPressed: () {
                  ref
                      .read(jsonFormatterViewModelProvider.notifier)
                      .validate(_inputController.text);
                },
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Validate'),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  ref
                      .read(jsonFormatterViewModelProvider.notifier)
                      .minify(_inputController.text);
                },
                icon: const Icon(Icons.compress),
                label: const Text('Minify'),
              ),
            ],
          ),

          const SizedBox(height: 24),

          ToolSection(
            title: 'Output',
            child: TextField(
              controller: TextEditingController(text: state.output),
              readOnly: true,
              maxLines: 15,
              minLines: 5,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
          ),

          if (state.error != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(
                  color: Theme.of(context).colorScheme.error,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Invalid JSON\n\n${state.error}',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ),
          ],

          if (state.isValid) ...[
            const SizedBox(height: 12),
            Text(
              '✓ Valid JSON',
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],

          const SizedBox(height: 12),

          Row(
            children: [
              CopyButton(text: state.output),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () {
                  _inputController.clear();

                  ref
                      .read(jsonFormatterViewModelProvider.notifier)
                      .clear();
                },
                icon: const Icon(Icons.clear),
                label: const Text('Clear'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}