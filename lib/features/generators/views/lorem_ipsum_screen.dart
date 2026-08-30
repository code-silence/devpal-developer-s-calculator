import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/tool_action_button.dart';
import '../../../core/widgets/tool_page.dart';
import '../../../core/widgets/tool_section.dart';
import '../view_models/lorem_ipsum_view_model.dart';

class LoremIpsumScreen extends ConsumerStatefulWidget {
  const LoremIpsumScreen({super.key});

  @override
  ConsumerState<LoremIpsumScreen> createState() => _LoremIpsumScreenState();
}

class _LoremIpsumScreenState extends ConsumerState<LoremIpsumScreen> {
  final _amountController = TextEditingController(text: '10');

  String _type = 'Words';

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _generate() {
    final amount = int.tryParse(_amountController.text);

    if (amount == null) {
      ref
          .read(loremIpsumViewModelProvider.notifier)
          .generate(type: _type, amount: 0);
      return;
    }

    ref
        .read(loremIpsumViewModelProvider.notifier)
        .generate(type: _type, amount: amount);
  }

  Future<void> _copy() async {
    final output = ref.read(loremIpsumViewModelProvider).output;

    if (output.isEmpty) return;

    await Clipboard.setData(ClipboardData(text: output));

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Copied to clipboard')));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(loremIpsumViewModelProvider);

    return ToolPage(
      title: 'Lorem Ipsum Generator',
      description:
          'Generate placeholder text for designs, prototypes and development.',
      toolId: 'lorem_ipsum',

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ToolSection(
            title: 'Generation Type',
            child: DropdownButtonFormField<String>(
              initialValue: _type,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: const [
                DropdownMenuItem(value: 'Words', child: Text('Words')),
                DropdownMenuItem(value: 'Sentences', child: Text('Sentences')),
                DropdownMenuItem(
                  value: 'Paragraphs',
                  child: Text('Paragraphs'),
                ),
              ],
              onChanged: (value) {
                if (value == null) return;

                setState(() {
                  _type = value;
                });
              },
            ),
          ),

          const SizedBox(height: 16),

          ToolSection(
            title: 'Amount',
            child: TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Enter amount',
              ),
            ),
          ),

          const SizedBox(height: 16),

          ToolActionButton(
            label: 'Generate',
            icon: Icons.auto_awesome,
            onPressed: _generate,
          ),

          const SizedBox(height: 24),

          if (state.error != null)
            Text(
              state.error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            )
          else
            ToolSection(
              title: 'Output',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (state.output.isEmpty)
                    const Text('Generated text will appear here.')
                  else
                    SelectableText(
                      state.output,
                      style: const TextStyle(height: 1.5),
                    ),
                  if (state.output.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _copy,
                      icon: const Icon(Icons.copy),
                      label: const Text('Copy'),
                    ),
                  ],
                ],
              ),
            ),

          const SizedBox(height: 12),

          OutlinedButton.icon(
            onPressed: () {
              _amountController.text = '10';
              setState(() {
                _type = 'Words';
              });

              ref.read(loremIpsumViewModelProvider.notifier).clear();
            },
            icon: const Icon(Icons.clear),
            label: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}
