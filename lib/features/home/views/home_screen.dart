import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dev Pal')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FilledButton.icon(
              onPressed: () {
                context.push('/tools/json');
              },
              icon: const Icon(Icons.data_object),
              label: const Text('JSON Formatter'),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () {
                context.push('/tools/base64');
              },
              icon: const Icon(Icons.code),
              label: const Text('Base64'),
            ),
            FilledButton.icon(
              onPressed: () {
                context.push('/tools/url');
              },
              icon: const Icon(Icons.link),
              label: const Text('URL Encoder / Decoder'),
            ),
            FilledButton.icon(
              onPressed: () {
                context.push('/tools/uuid');
              },
              icon: const Icon(Icons.fingerprint),
              label: const Text('UUID Generator'),
            ),
            FilledButton.icon(
              onPressed: () {
                context.push('/tools/timestamp');
              },
              icon: const Icon(Icons.access_time),
              label: const Text('Timestamp Converter'),
            ),
            FilledButton.icon(
              onPressed: () {
                context.push('/tools/color');
              },
              icon: const Icon(Icons.palette),
              label: const Text('Color Converter'),
            ),
          ],
        ),
      ),
    );
  }
}
