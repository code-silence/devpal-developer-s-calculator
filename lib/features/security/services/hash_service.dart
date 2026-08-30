import 'dart:convert';

import 'package:crypto/crypto.dart' as crypto;

class HashService {
  String md5(String input) {
    return crypto.md5.convert(utf8.encode(input)).toString();
  }

  String sha1(String input) {
    return crypto.sha1.convert(utf8.encode(input)).toString();
  }

  String sha256(String input) {
    return crypto.sha256.convert(utf8.encode(input)).toString();
  }

  String sha512(String input) {
    return crypto.sha512.convert(utf8.encode(input)).toString();
  }
}