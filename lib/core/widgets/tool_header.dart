import 'package:flutter/material.dart';

class ToolHeader extends StatelessWidget {
  final String title;
  final String? description;

  const ToolHeader({
    super.key,
    required this.title,
    this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        if (description != null) ...[
          const SizedBox(height: 6),
          Text(description!),
        ],
      ],
    );
  }
}