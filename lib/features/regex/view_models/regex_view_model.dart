import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/regex_service.dart';

final regexViewModelProvider =
    NotifierProvider<RegexViewModel, RegexState>(
  RegexViewModel.new,
);

class RegexState {
  final bool hasResult;
  final bool hasMatch;
  final int matchCount;
  final List<String> matches;
  final List<List<String>> captureGroups;
  final String replaced;
  final List<String> split;
  final String? error;

  const RegexState({
    this.hasResult = false,
    this.hasMatch = false,
    this.matchCount = 0,
    this.matches = const [],
    this.captureGroups = const [],
    this.replaced = '',
    this.split = const [],
    this.error,
  });
}

class RegexViewModel extends Notifier<RegexState> {
  final RegexService _service = RegexService();

  @override
  RegexState build() {
    return const RegexState();
  }

  void test({
    required String pattern,
    required String input,
    String replacement = '',
    bool caseSensitive = true,
    bool multiLine = false,
  }) {
    if (pattern.isEmpty) {
      state = const RegexState(
        error: 'Please enter a regular expression.',
      );
      return;
    }

    if (input.isEmpty) {
      state = const RegexState(
        error: 'Please enter test text.',
      );
      return;
    }

    try {
      final result = _service.test(
        pattern: pattern,
        input: input,
        replacement: replacement,
        caseSensitive: caseSensitive,
        multiLine: multiLine,
      );

      state = RegexState(
        hasResult: true,
        hasMatch: result.hasMatch,
        matchCount: result.matchCount,
        matches: result.matches,
        captureGroups: result.captureGroups,
        replaced: result.replaced,
        split: result.split,
      );
    } on FormatException catch (e) {
      state = RegexState(
        error: 'Invalid regular expression: ${e.message}',
      );
    } catch (_) {
      state = const RegexState(
        error: 'Unable to process the regular expression.',
      );
    }
  }

  void clear() {
    state = const RegexState();
  }
}