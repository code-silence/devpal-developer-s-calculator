import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/hash_service.dart';

final hashViewModelProvider =
    NotifierProvider<HashViewModel, HashState>(
  HashViewModel.new,
);

class HashState {
  final String md5;
  final String sha1;
  final String sha256;
  final String sha512;
  final String? error;

  const HashState({
    this.md5 = '',
    this.sha1 = '',
    this.sha256 = '',
    this.sha512 = '',
    this.error,
  });
}

class HashViewModel extends Notifier<HashState> {
  final HashService _service = HashService();

  @override
  HashState build() {
    return const HashState();
  }

  void generate(String input) {
    if (input.isEmpty) {
      state = const HashState(
        error: 'Please enter some text.',
      );
      return;
    }

    state = HashState(
      md5: _service.md5(input),
      sha1: _service.sha1(input),
      sha256: _service.sha256(input),
      sha512: _service.sha512(input),
    );
  }

  void clear() {
    state = const HashState();
  }
}