import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/copy_button.dart';
import '../../../core/widgets/tool_action_button.dart';
import '../../../core/widgets/tool_page.dart';
import '../../../core/widgets/tool_section.dart';
import '../view_models/jwt_view_model.dart';

class JwtScreen extends ConsumerStatefulWidget {
  const JwtScreen({super.key});

  @override
  ConsumerState<JwtScreen> createState() => _JwtScreenState();
}

class _JwtScreenState extends ConsumerState<JwtScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _decode() {
    ref.read(jwtViewModelProvider.notifier).decode(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(jwtViewModelProvider);

    return ToolPage(
      title: 'JWT Decoder',
      description: 'Decode the header and payload of a JSON Web Token locally.',
      toolId: 'jwt',

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline),
                SizedBox(width: 10),
                Expanded(
                  child: Text('Decoding a JWT does not verify its signature.'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          ToolSection(
            title: 'JWT',
            child: TextField(
              controller: _controller,
              maxLines: 8,
              minLines: 5,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Paste JWT here...',
                alignLabelWithHint: true,
              ),
            ),
          ),

          const SizedBox(height: 16),

          ToolActionButton(
            label: 'Decode JWT',
            icon: Icons.lock_open,
            onPressed: _decode,
          ),

          const SizedBox(height: 24),

          if (state.error != null)
            Text(
              state.error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            )
          else if (state.hasResult)
            _JwtResults(state: state)
          else
            const ToolSection(
              title: 'Result',
              child: Text('Paste a JWT and decode it.'),
            ),

          const SizedBox(height: 12),

          OutlinedButton.icon(
            onPressed: () {
              _controller.clear();

              ref.read(jwtViewModelProvider.notifier).clear();
            },
            icon: const Icon(Icons.clear),
            label: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}

class _JwtResults extends StatelessWidget {
  final JwtState state;

  const _JwtResults({required this.state});

  String _prettyJson(Map<String, dynamic> data) {
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  @override
  Widget build(BuildContext context) {
    final headerJson = _prettyJson(state.header);
    final payloadJson = _prettyJson(state.payload);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ToolSection(
          title: 'Header',
          child: _CopyableCode(value: headerJson),
        ),

        const SizedBox(height: 16),

        ToolSection(
          title: 'Payload',
          child: _CopyableCode(value: payloadJson),
        ),

        const SizedBox(height: 16),

        ToolSection(
          title: 'Algorithm',
          child: Text(state.header['alg']?.toString() ?? 'Not specified'),
        ),

        const SizedBox(height: 16),

        ToolSection(
          title: 'Type',
          child: Text(state.header['typ']?.toString() ?? 'Not specified'),
        ),

        if (state.expiration != null) ...[
          const SizedBox(height: 16),
          ToolSection(
            title: 'Expiration',
            child: Row(
              children: [
                Icon(
                  state.isExpired
                      ? Icons.error_outline
                      : Icons.check_circle_outline,
                  color: state.isExpired
                      ? Theme.of(context).colorScheme.error
                      : Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    state.isExpired
                        ? 'Expired: ${state.expiration!.toUtc()} UTC'
                        : 'Valid until: ${state.expiration!.toUtc()} UTC',
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 16),

        ToolSection(
          title: 'Signature',
          child: _CopyableCode(value: state.signature),
        ),
      ],
    );
  }
}

class _CopyableCode extends StatelessWidget {
  final String value;

  const _CopyableCode({required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: SelectableText(
            value.isEmpty ? '-' : value,
            style: const TextStyle(fontFamily: 'monospace'),
          ),
        ),
        const SizedBox(width: 8),
        CopyButton(text: value),
      ],
    );
  }
}
