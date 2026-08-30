import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/lorem_ipsum_service.dart';

final loremIpsumViewModelProvider =
    NotifierProvider<LoremIpsumViewModel, LoremIpsumState>(
  LoremIpsumViewModel.new,
);

class LoremIpsumState {
  final String output;
  final String? error;

  const LoremIpsumState({
    this.output = '',
    this.error,
  });
}

class LoremIpsumViewModel extends Notifier<LoremIpsumState> {
  final LoremIpsumService _service = LoremIpsumService();

  @override
  LoremIpsumState build() {
    return const LoremIpsumState();
  }

  void generate({
    required String type,
    required int amount,
  }) {
    if (amount <= 0) {
      state = const LoremIpsumState(
        error: 'Amount must be greater than 0.',
      );
      return;
    }

    String result;

    switch (type) {
      case 'Words':
        result = _service.generateWords(amount);
        break;

      case 'Sentences':
        result = _service.generateSentences(amount);
        break;

      case 'Paragraphs':
        result = _service.generateParagraphs(amount);
        break;

      default:
        state = const LoremIpsumState(
          error: 'Invalid generation type.',
        );
        return;
    }

    state = LoremIpsumState(output: result);
  }

  void clear() {
    state = const LoremIpsumState();
  }
}