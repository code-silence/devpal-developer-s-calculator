import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/number_base_service.dart';

final numberBaseViewModelProvider =
    NotifierProvider<NumberBaseViewModel, NumberBaseState>(
  NumberBaseViewModel.new,
);

class NumberBaseState {
  final String binary;
  final String decimal;
  final String octal;
  final String hexadecimal;
  final String? error;

  const NumberBaseState({
    this.binary = '',
    this.decimal = '',
    this.octal = '',
    this.hexadecimal = '',
    this.error,
  });
}

class NumberBaseViewModel extends Notifier<NumberBaseState> {
  final NumberBaseService _service = NumberBaseService();

  @override
  NumberBaseState build() {
    return const NumberBaseState();
  }

  void convert(String input, int inputBase) {
    if (input.trim().isEmpty) {
      state = const NumberBaseState(
        error: 'Please enter a number.',
      );
      return;
    }

    try {
      final value = _service.parse(input, inputBase);

      state = NumberBaseState(
        binary: _service.convert(value, 2),
        decimal: _service.convert(value, 10),
        octal: _service.convert(value, 8),
        hexadecimal: _service.convert(value, 16),
      );
    } on FormatException {
      state = const NumberBaseState(
        error: 'Invalid number for the selected base.',
      );
    } catch (_) {
      state = const NumberBaseState(
        error: 'Unable to convert the number.',
      );
    }
  }

  void clear() {
    state = const NumberBaseState();
  }
}