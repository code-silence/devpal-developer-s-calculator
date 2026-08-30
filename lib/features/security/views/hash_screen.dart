import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/copy_button.dart';
import '../../../core/widgets/tool_action_button.dart';
import '../../../core/widgets/tool_page.dart';
import '../../../core/widgets/tool_section.dart';
import '../view_models/hash_view_model.dart';

class HashScreen extends ConsumerStatefulWidget {
  const HashScreen({super.key});

  @override
  ConsumerState<HashScreen> createState() => _HashScreenState();
}

class _HashScreenState extends ConsumerState<HashScreen> {
  final TextEditingController _inputController =
      TextEditingController();

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(hashViewModelProvider);

    return ToolPage(
      title: 'Hash Generator',
      description:
          'Generate common cryptographic hashes from text.',
            toolId: 'hash',

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ToolSection(
            title: 'Input',
            child: TextField(
              controller: _inputController,
              maxLines: 7,
              minLines: 5,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Enter text to hash...',
                alignLabelWithHint: true,
              ),
            ),
          ),

          const SizedBox(height: 16),

          ToolActionButton(
            label: 'Generate Hashes',
            icon: Icons.lock,
            onPressed: () {
              ref
                  .read(hashViewModelProvider.notifier)
                  .generate(_inputController.text);
            },
          ),

          const SizedBox(height: 24),

          ToolSection(
            title: 'Results',
            child: state.error != null
                ? Text(
                    state.error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  )
                : Column(
                    children: [
                      _HashOutput(
                        label: 'MD5',
                        value: state.md5,
                      ),
                      _HashOutput(
                        label: 'SHA-1',
                        value: state.sha1,
                      ),
                      _HashOutput(
                        label: 'SHA-256',
                        value: state.sha256,
                      ),
                      _HashOutput(
                        label: 'SHA-512',
                        value: state.sha512,
                      ),
                    ],
                  ),
          ),

          const SizedBox(height: 12),

          OutlinedButton.icon(
            onPressed: () {
              _inputController.clear();

              ref
                  .read(hashViewModelProvider.notifier)
                  .clear();
            },
            icon: const Icon(Icons.clear),
            label: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}

class _HashOutput extends StatelessWidget {
  final String label;
  final String value;

  const _HashOutput({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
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
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SelectableText(
                  value.isEmpty ? '-' : value,
                ),
              ),
              const SizedBox(width: 8),
              CopyButton(text: value),
            ],
          ),
        ],
      ),
    );
  }
}