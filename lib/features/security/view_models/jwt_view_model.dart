import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/jwt_service.dart';

final jwtViewModelProvider =
    NotifierProvider<JwtViewModel, JwtState>(
  JwtViewModel.new,
);

class JwtState {
  final bool hasResult;
  final Map<String, dynamic> header;
  final Map<String, dynamic> payload;
  final String signature;
  final DateTime? expiration;
  final bool isExpired;
  final String? error;

  const JwtState({
    this.hasResult = false,
    this.header = const {},
    this.payload = const {},
    this.signature = '',
    this.expiration,
    this.isExpired = false,
    this.error,
  });
}

class JwtViewModel extends Notifier<JwtState> {
  final JwtService _service = JwtService();

  @override
  JwtState build() {
    return const JwtState();
  }

  void decode(String token) {
    if (token.trim().isEmpty) {
      state = const JwtState(
        error: 'Please enter a JWT.',
      );
      return;
    }

    try {
      final result = _service.decode(token);

      state = JwtState(
        hasResult: true,
        header: result.header,
        payload: result.payload,
        signature: result.signature,
        expiration: result.expiration,
        isExpired: result.isExpired,
      );
    } on FormatException catch (e) {
      state = JwtState(
        error: e.message,
      );
    } catch (_) {
      state = const JwtState(
        error: 'Unable to decode JWT.',
      );
    }
  }

  void clear() {
    state = const JwtState();
  }
}