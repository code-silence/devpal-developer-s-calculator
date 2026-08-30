import 'dart:convert';

class JsonService {
  String format(String input) {
    final decoded = jsonDecode(input);

    return const JsonEncoder.withIndent('  ').convert(decoded);
  }

  String minify(String input) {
    final decoded = jsonDecode(input);

    return jsonEncode(decoded);
  }

  bool isValid(String input) {
    try {
      jsonDecode(input);
      return true;
    } catch (_) {
      return false;
    }
  }

  String getError(String input) {
    try {
      jsonDecode(input);
      return '';
    } on FormatException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }
}