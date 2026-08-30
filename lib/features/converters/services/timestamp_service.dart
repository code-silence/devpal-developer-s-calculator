class TimestampService {
  DateTime fromSeconds(int timestamp) {
    return DateTime.fromMillisecondsSinceEpoch(
      timestamp * 1000,
      isUtc: true,
    );
  }

  DateTime fromMilliseconds(int timestamp) {
    return DateTime.fromMillisecondsSinceEpoch(
      timestamp,
      isUtc: true,
    );
  }

  int toSeconds(DateTime dateTime) {
    return dateTime.millisecondsSinceEpoch ~/ 1000;
  }

  int toMilliseconds(DateTime dateTime) {
    return dateTime.millisecondsSinceEpoch;
  }

  String formatUtc(DateTime dateTime) {
    return dateTime.toUtc().toIso8601String();
  }

  String formatLocal(DateTime dateTime) {
    return dateTime.toLocal().toString();
  }
}