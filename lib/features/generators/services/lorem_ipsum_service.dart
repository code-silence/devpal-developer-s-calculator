class LoremIpsumService {
  static const List<String> _words = [
    'lorem',
    'ipsum',
    'dolor',
    'sit',
    'amet',
    'consectetur',
    'adipiscing',
    'elit',
    'sed',
    'do',
    'eiusmod',
    'tempor',
    'incididunt',
    'ut',
    'labore',
    'et',
    'dolore',
    'magna',
    'aliqua',
    'enim',
    'ad',
    'minim',
    'veniam',
    'quis',
    'nostrud',
    'exercitation',
    'ullamco',
    'laboris',
    'nisi',
    'aliquip',
    'ex',
    'ea',
    'commodo',
    'consequat',
    'duis',
    'aute',
    'irure',
    'reprehenderit',
    'voluptate',
    'velit',
    'esse',
    'cillum',
    'fugiat',
    'nulla',
    'pariatur',
    'excepteur',
    'sint',
    'occaecat',
    'cupidatat',
    'non',
    'proident',
    'sunt',
    'culpa',
    'qui',
    'officia',
    'deserunt',
    'mollit',
    'anim',
    'id',
    'est',
    'laborum',
  ];

  String generateWords(int count) {
    if (count <= 0) return '';

    final result = <String>[];

    for (var i = 0; i < count; i++) {
      result.add(_words[i % _words.length]);
    }

    return result.join(' ');
  }

  String generateSentences(int count) {
    if (count <= 0) return '';

    final sentences = <String>[];

    for (var i = 0; i < count; i++) {
      final start = (i * 7) % _words.length;
      final words = <String>[];

      for (var j = 0; j < 10; j++) {
        words.add(_words[(start + j) % _words.length]);
      }

      final sentence =
          '${words.join(' ')[0].toUpperCase()}'
          '${words.join(' ').substring(1)}.';

      sentences.add(sentence);
    }

    return sentences.join(' ');
  }

  String generateParagraphs(int count) {
    if (count <= 0) return '';

    final paragraphs = <String>[];

    for (var i = 0; i < count; i++) {
      paragraphs.add(generateSentences(5));
    }

    return paragraphs.join('\n\n');
  }
}