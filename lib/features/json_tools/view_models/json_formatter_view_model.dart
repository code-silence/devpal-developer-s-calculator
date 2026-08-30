import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/json_service.dart';

final jsonFormatterViewModelProvider =
    NotifierProvider<JsonFormatterViewModel, JsonFormatterState>(
  JsonFormatterViewModel.new,
);

class JsonFormatterState {
  final String output;
  final String? error;
  final bool isValid;

  const JsonFormatterState({
    this.output = '',
    this.error,
    this.isValid = false,
  });
}

class JsonFormatterViewModel extends Notifier<JsonFormatterState> {
  final JsonService _jsonService = JsonService();

  @override
  JsonFormatterState build() {
    return const JsonFormatterState();
  }

  void format(String input) {
    if (input.trim().isEmpty) {
      state = const JsonFormatterState(
        error: 'Please enter some JSON.',
      );
      return;
    }

    try {
      final result = _jsonService.format(input);

      state = JsonFormatterState(
        output: result,
        isValid: true,
      );
    } catch (_) {
      state = JsonFormatterState(
        error: _jsonService.getError(input),
      );
    }
  }

  void minify(String input) {
    if (input.trim().isEmpty) {
      state = const JsonFormatterState(
        error: 'Please enter some JSON.',
      );
      return;
    }

    try {
      final result = _jsonService.minify(input);

      state = JsonFormatterState(
        output: result,
        isValid: true,
      );
    } catch (_) {
      state = JsonFormatterState(
        error: _jsonService.getError(input),
      );
    }
  }

  void validate(String input) {
    if (input.trim().isEmpty) {
      state = const JsonFormatterState(
        error: 'Please enter some JSON.',
      );
      return;
    }

    if (_jsonService.isValid(input)) {
      state = const JsonFormatterState(
        output: 'Valid JSON',
        isValid: true,
      );
    } else {
      state = JsonFormatterState(
        error: _jsonService.getError(input),
      );
    }
  }

  void clear() {
    state = const JsonFormatterState();
  }
}