import 'dart:convert';

class JwtResult {
  final Map<String, dynamic> header;
  final Map<String, dynamic> payload;
  final String signature;
  final DateTime? expiration;
  final bool isExpired;

  const JwtResult({
    required this.header,
    required this.payload,
    required this.signature,
    required this.expiration,
    required this.isExpired,
  });
}

class JwtService {
  JwtResult decode(String token) {
    final parts = token.trim().split('.');

    if (parts.length != 3) {
      throw const FormatException(
        'A JWT must contain three parts separated by dots.',
      );
    }

    final header = _decodeJson(parts[0]);
    final payload = _decodeJson(parts[1]);

    final signature = parts[2];

    DateTime? expiration;
    bool isExpired = false;

    final exp = payload['exp'];

    if (exp is num) {
      expiration =
          DateTime.fromMillisecondsSinceEpoch(
        (exp * 1000).toInt(),
        isUtc: true,
      );

      isExpired = expiration.isBefore(DateTime.now().toUtc());
    }

    return JwtResult(
      header: header,
      payload: payload,
      signature: signature,
      expiration: expiration,
      isExpired: isExpired,
    );
  }

  Map<String, dynamic> _decodeJson(String value) {
    try {
      final normalized = base64Url.normalize(value);

      final decoded = utf8.decode(
        base64Url.decode(normalized),
      );

      final json = jsonDecode(decoded);

      if (json is! Map<String, dynamic>) {
        throw const FormatException(
          'JWT section must contain a JSON object.',
        );
      }

      return json;
    } catch (_) {
      throw const FormatException(
        'Invalid Base64URL or JSON data.',
      );
    }
  }
}