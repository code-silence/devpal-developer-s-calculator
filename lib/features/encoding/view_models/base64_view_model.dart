import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/base64_service.dart';

final base64ViewModelProvider =
    NotifierProvider<Base64ViewModel, Base64State>(
  Base64ViewModel.new,
);

class Base64State {
  final String output;
  final String? error;

  const Base64State({
    this.output = '',
    this.error,
  });
}

class Base64ViewModel extends Notifier<Base64State> {
  final Base64Service _service = Base64Service();

  @override
  Base64State build() {
    return const Base64State();
  }

  void encode(String input) {
    if (input.isEmpty) {
      state = const Base64State(
        error: 'Please enter some text.',
      );
      return;
    }

    try {
      state = Base64State(
        output: _service.encode(input),
      );
    } catch (e) {
      state = Base64State(
        error: e.toString(),
      );
    }
  }

  void decode(String input) {
    if (input.trim().isEmpty) {
      state = const Base64State(
        error: 'Please enter Base64 text.',
      );
      return;
    }

    try {
      state = Base64State(
        output: _service.decode(input.trim()),
      );
    } on FormatException {
      state = const Base64State(
        error: 'Invalid Base64 input.',
      );
    } catch (_) {
      state = const Base64State(
        error: 'Unable to decode the Base64 input.',
      );
    }
  }

  void clear() {
    state = const Base64State();
  }
}