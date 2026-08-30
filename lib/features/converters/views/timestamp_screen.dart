import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/copy_button.dart';
import '../../../core/widgets/tool_action_button.dart';
import '../../../core/widgets/tool_page.dart';
import '../../../core/widgets/tool_section.dart';
import '../view_models/timestamp_view_model.dart';

class TimestampScreen extends ConsumerStatefulWidget {
  const TimestampScreen({super.key});

  @override
  ConsumerState<TimestampScreen> createState() => _TimestampScreenState();
}

class _TimestampScreenState extends ConsumerState<TimestampScreen> {
  final TextEditingController _timestampController =
      TextEditingController();

  final TextEditingController _dateTimeController =
      TextEditingController();

  @override
  void dispose() {
    _timestampController.dispose();
    _dateTimeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(timestampViewModelProvider);

    return ToolPage(
      title: 'Timestamp Converter',
      description: 'Convert Unix timestamps and date/time values.',
      toolId: 'timestamp',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ToolSection(
            title: 'Unix Timestamp',
            child: TextField(
              controller: _timestampController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Example: 1756468800',
              ),
            ),
          ),

          const SizedBox(height: 12),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ToolActionButton(
                label: 'Seconds',
                icon: Icons.access_time,
                onPressed: () {
                  ref
                      .read(timestampViewModelProvider.notifier)
                      .fromTimestamp(
                        _timestampController.text,
                        false,
                      );
                },
              ),
              OutlinedButton.icon(
                onPressed: () {
                  ref
                      .read(timestampViewModelProvider.notifier)
                      .fromTimestamp(
                        _timestampController.text,
                        true,
                      );
                },
                icon: const Icon(Icons.timer),
                label: const Text('Milliseconds'),
              ),
            ],
          ),

          const SizedBox(height: 24),

          ToolSection(
            title: 'Date / Time',
            child: TextField(
              controller: _dateTimeController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Example: 2025-08-29 12:00:00',
              ),
            ),
          ),

          const SizedBox(height: 12),

          OutlinedButton.icon(
            onPressed: () {
              ref
                  .read(timestampViewModelProvider.notifier)
                  .fromDateTime(
                    _dateTimeController.text,
                  );
            },
            icon: const Icon(Icons.calendar_today),
            label: const Text('Convert Date / Time'),
          ),

          const SizedBox(height: 24),

          ToolSection(
            title: 'Output',
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: state.error != null
                  ? Text(
                      state.error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    )
                  : Column(
                      children: [
                        _OutputRow(
                          label: 'Unix Seconds',
                          value: state.seconds,
                        ),
                        const SizedBox(height: 16),
                        _OutputRow(
                          label: 'Unix Milliseconds',
                          value: state.milliseconds,
                        ),
                        const SizedBox(height: 16),
                        _OutputRow(
                          label: 'Local Time',
                          value: state.localTime,
                        ),
                        const SizedBox(height: 16),
                        _OutputRow(
                          label: 'UTC',
                          value: state.utcTime,
                        ),
                      ],
                    ),
            ),
          ),

          const SizedBox(height: 12),

          OutlinedButton.icon(
            onPressed: () {
              _timestampController.clear();
              _dateTimeController.clear();

              ref
                  .read(timestampViewModelProvider.notifier)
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

class _OutputRow extends StatelessWidget {
  final String label;
  final String value;

  const _OutputRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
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
    );
  }
}