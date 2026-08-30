import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CopyButton extends StatelessWidget {
  final String text;

  const CopyButton({
    super.key,
    required this.text,
  });

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(
      ClipboardData(text: text),
    );

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Copied to clipboard'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: text.isEmpty ? null : () => _copy(context),
      icon: const Icon(Icons.copy),
      label: const Text('Copy'),
    );
  }
}