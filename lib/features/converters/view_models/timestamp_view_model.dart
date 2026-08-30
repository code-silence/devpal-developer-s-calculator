import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/timestamp_service.dart';

final timestampViewModelProvider =
    NotifierProvider<TimestampViewModel, TimestampState>(
  TimestampViewModel.new,
);

class TimestampState {
  final String seconds;
  final String milliseconds;
  final String localTime;
  final String utcTime;
  final String? error;

  const TimestampState({
    this.seconds = '',
    this.milliseconds = '',
    this.localTime = '',
    this.utcTime = '',
    this.error,
  });
}

class TimestampViewModel extends Notifier<TimestampState> {
  final TimestampService _service = TimestampService();

  @override
  TimestampState build() {
    return const TimestampState();
  }

  void fromTimestamp(String input, bool isMilliseconds) {
    if (input.trim().isEmpty) {
      state = const TimestampState(
        error: 'Please enter a Unix timestamp.',
      );
      return;
    }

    try {
      final timestamp = int.parse(input.trim());

      final dateTime = isMilliseconds
          ? _service.fromMilliseconds(timestamp)
          : _service.fromSeconds(timestamp);

      state = TimestampState(
        seconds: _service.toSeconds(dateTime).toString(),
        milliseconds: _service.toMilliseconds(dateTime).toString(),
        localTime: _service.formatLocal(dateTime),
        utcTime: _service.formatUtc(dateTime),
      );
    } on FormatException {
      state = const TimestampState(
        error: 'Invalid timestamp. Please enter a whole number.',
      );
    } catch (_) {
      state = const TimestampState(
        error: 'Unable to convert the timestamp.',
      );
    }
  }

  void fromDateTime(String input) {
    if (input.trim().isEmpty) {
      state = const TimestampState(
        error: 'Please enter a date and time.',
      );
      return;
    }

    try {
      final dateTime = DateTime.parse(input.trim());

      state = TimestampState(
        seconds: _service.toSeconds(dateTime).toString(),
        milliseconds: _service.toMilliseconds(dateTime).toString(),
        localTime: _service.formatLocal(dateTime),
        utcTime: _service.formatUtc(dateTime),
      );
    } on FormatException {
      state = const TimestampState(
        error: 'Invalid date/time format.',
      );
    } catch (_) {
      state = const TimestampState(
        error: 'Unable to convert the date/time.',
      );
    }
  }

  void clear() {
    state = const TimestampState();
  }
}