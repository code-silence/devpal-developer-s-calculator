import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/url_service.dart';

final urlViewModelProvider =
    NotifierProvider<UrlViewModel, UrlState>(
  UrlViewModel.new,
);

class UrlState {
  final String output;
  final String? error;

  const UrlState({
    this.output = '',
    this.error,
  });
}

class UrlViewModel extends Notifier<UrlState> {
  final UrlService _service = UrlService();

  @override
  UrlState build() {
    return const UrlState();
  }

  void encode(String input) {
    if (input.isEmpty) {
      state = const UrlState(
        error: 'Please enter some text.',
      );
      return;
    }

    try {
      state = UrlState(
        output: _service.encode(input),
      );
    } catch (_) {
      state = const UrlState(
        error: 'Unable to encode the input.',
      );
    }
  }

  void decode(String input) {
    if (input.isEmpty) {
      state = const UrlState(
        error: 'Please enter an encoded URL.',
      );
      return;
    }

    try {
      state = UrlState(
        output: _service.decode(input),
      );
    } on FormatException {
      state = const UrlState(
        error: 'Invalid URL encoded input.',
      );
    } catch (_) {
      state = const UrlState(
        error: 'Unable to decode the input.',
      );
    }
  }

  void clear() {
    state = const UrlState();
  }
}