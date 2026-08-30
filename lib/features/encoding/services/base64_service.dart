import 'dart:convert';

class Base64Service {
  String encode(String input) {
    final bytes = utf8.encode(input);
    return base64Encode(bytes);
  }

  String decode(String input) {
    final bytes = base64Decode(input);
    return utf8.decode(bytes);
  }

  bool isValid(String input) {
    try {
      base64Decode(input);
      return true;
    } catch (_) {
      return false;
    }
  }
}