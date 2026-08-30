import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/copy_button.dart';
import '../../../core/widgets/tool_action_button.dart';
import '../../../core/widgets/tool_page.dart';
import '../../../core/widgets/tool_section.dart';
import '../view_models/uuid_view_model.dart';

class UuidScreen extends ConsumerWidget {
  const UuidScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uuid = ref.watch(uuidViewModelProvider);

    return ToolPage(
      title: 'UUID Generator',
      description: 'Generate random UUID version 4 identifiers.',
      toolId: 'uuid',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ToolSection(
            title: 'Generated UUID',
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(
                uuid.isEmpty ? 'No UUID generated yet' : uuid,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ToolActionButton(
                label: 'Generate',
                icon: Icons.refresh,
                onPressed: () {
                  ref
                      .read(uuidViewModelProvider.notifier)
                      .generate();
                },
              ),
              CopyButton(text: uuid),
              OutlinedButton.icon(
                onPressed: () {
                  ref
                      .read(uuidViewModelProvider.notifier)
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