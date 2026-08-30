import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/copy_button.dart';
import '../../../core/widgets/tool_action_button.dart';
import '../../../core/widgets/tool_page.dart';
import '../../../core/widgets/tool_section.dart';
import '../view_models/url_view_model.dart';

class UrlScreen extends ConsumerStatefulWidget {
  const UrlScreen({super.key});

  @override
  ConsumerState<UrlScreen> createState() => _UrlScreenState();
}

class _UrlScreenState extends ConsumerState<UrlScreen> {
  final TextEditingController _inputController = TextEditingController();

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(urlViewModelProvider);

    return ToolPage(
      title: 'URL Encoder / Decoder',
      description: 'Encode or decode URL components safely.',
        toolId: 'url_encoder',

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ToolSection(
            title: 'Input',
            child: TextField(
              controller: _inputController,
              maxLines: 8,
              minLines: 5,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Enter text or encoded URL...',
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
                label: 'Encode',
                icon: Icons.link,
                onPressed: () {
                  ref
                      .read(urlViewModelProvider.notifier)
                      .encode(_inputController.text);
                },
              ),
              OutlinedButton.icon(
                onPressed: () {
                  ref
                      .read(urlViewModelProvider.notifier)
                      .decode(_inputController.text);
                },
                icon: const Icon(Icons.link_off),
                label: const Text('Decode'),
              ),
            ],
          ),

          const SizedBox(height: 24),

          ToolSection(
            title: 'Output',
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(
                minHeight: 120,
              ),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline,
                ),
                borderRadius: BorderRadius.circular(4),
              ),
              child: SelectableText(
                state.output.isEmpty
                    ? 'Output will appear here'
                    : state.output,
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
                state.error!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                ),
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
                      .read(urlViewModelProvider.notifier)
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