import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/copy_button.dart';
import '../../../core/widgets/tool_action_button.dart';
import '../../../core/widgets/tool_page.dart';
import '../../../core/widgets/tool_section.dart';
import '../view_models/number_base_view_model.dart';

class NumberBaseScreen extends ConsumerStatefulWidget {
  const NumberBaseScreen({super.key});

  @override
  ConsumerState<NumberBaseScreen> createState() =>
      _NumberBaseScreenState();
}

class _NumberBaseScreenState
    extends ConsumerState<NumberBaseScreen> {
  final TextEditingController _inputController =
      TextEditingController();

  int _selectedBase = 10;

  final Map<int, String> _baseNames = {
    2: 'Binary',
    8: 'Octal',
    10: 'Decimal',
    16: 'Hexadecimal',
  };

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _convert() {
    ref
        .read(numberBaseViewModelProvider.notifier)
        .convert(
          _inputController.text,
          _selectedBase,
        );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(numberBaseViewModelProvider);

    return ToolPage(
      title: 'Number Base Converter',
      description:
          'Convert numbers between binary, decimal, octal and hexadecimal.',
      toolId: 'number_base',

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ToolSection(
            title: 'Input',
            child: TextField(
              controller: _inputController,
              keyboardType: TextInputType.text,
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                hintText: 'Enter ${_baseNames[_selectedBase]} number...',
              ),
              onSubmitted: (_) => _convert(),
            ),
          ),

          const SizedBox(height: 12),

          DropdownButtonFormField<int>(
            initialValue: _selectedBase,
            decoration: const InputDecoration(
              labelText: 'Input Base',
              border: OutlineInputBorder(),
            ),
            items: _baseNames.entries.map((entry) {
              return DropdownMenuItem<int>(
                value: entry.key,
                child: Text('${entry.value} (Base ${entry.key})'),
              );
            }).toList(),
            onChanged: (value) {
              if (value == null) return;

              setState(() {
                _selectedBase = value;
              });

              if (_inputController.text.trim().isNotEmpty) {
                _convert();
              }
            },
          ),

          const SizedBox(height: 16),

          ToolActionButton(
            label: 'Convert',
            icon: Icons.transform,
            onPressed: _convert,
          ),

          const SizedBox(height: 24),

          ToolSection(
            title: 'Output',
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
                        label: 'Binary',
                        value: state.binary,
                      ),
                      _OutputRow(
                        label: 'Decimal',
                        value: state.decimal,
                      ),
                      _OutputRow(
                        label: 'Octal',
                        value: state.octal,
                      ),
                      _OutputRow(
                        label: 'Hexadecimal',
                        value: state.hexadecimal,
                      ),
                    ],
                  ),
          ),

          const SizedBox(height: 12),

          OutlinedButton.icon(
            onPressed: () {
              _inputController.clear();

              ref
                  .read(numberBaseViewModelProvider.notifier)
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
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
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
                SelectableText(
                  value.isEmpty ? '-' : value,
                ),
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