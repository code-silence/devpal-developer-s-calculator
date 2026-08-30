import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/uuid_service.dart';

final uuidViewModelProvider =
    NotifierProvider<UuidViewModel, String>(
  UuidViewModel.new,
);

class UuidViewModel extends Notifier<String> {
  final UuidService _service = UuidService();

  @override
  String build() {
    return '';
  }

  void generate() {
    state = _service.generate();
  }

  void clear() {
    state = '';
  }
}