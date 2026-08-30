import 'package:flutter/material.dart';
import '../widgets/favourite_button.dart';

class ToolPage extends StatelessWidget {
  final String title;
  final String description;
  final Widget child;
  final String? toolId;

  const ToolPage({
    super.key,
    required this.title,
    required this.description,
    required this.child,
    this.toolId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [if (toolId != null) FavoriteButton(toolId: toolId!)],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(description, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 24),
              child,
            ],
          ),
        ),
      ),
    );
  }
}
