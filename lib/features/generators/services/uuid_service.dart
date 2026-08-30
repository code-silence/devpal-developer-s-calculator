import 'package:uuid/uuid.dart';

class UuidService {
  final Uuid _uuid = const Uuid();

  String generate() {
    return _uuid.v4();
  }
}