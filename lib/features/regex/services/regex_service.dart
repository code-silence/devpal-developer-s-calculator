class RegexResult {
  final bool hasMatch;
  final int matchCount;
  final List<String> matches;
  final List<List<String>> captureGroups;
  final String replaced;
  final List<String> split;

  const RegexResult({
    required this.hasMatch,
    required this.matchCount,
    required this.matches,
    required this.captureGroups,
    required this.replaced,
    required this.split,
  });
}

class RegexService {
  RegexResult test({
    required String pattern,
    required String input,
    String replacement = '',
    bool caseSensitive = true,
    bool multiLine = false,
    bool unicode = true,
  }) {
    final regex = RegExp(
      pattern,
      caseSensitive: caseSensitive,
      multiLine: multiLine,
      unicode: unicode,
    );

    final matches = regex.allMatches(input).toList();

    final matchTexts = matches.map((match) => match.group(0) ?? '').toList();

    final captureGroups = matches.map((match) {
      return List.generate(
        match.groupCount,
        (index) => match.group(index + 1) ?? '',
      );
    }).toList();

    return RegexResult(
      hasMatch: matches.isNotEmpty,
      matchCount: matches.length,
      matches: matchTexts,
      captureGroups: captureGroups,
      replaced: input.replaceAll(regex, replacement),
      split: input.split(regex),
    );
  }
}