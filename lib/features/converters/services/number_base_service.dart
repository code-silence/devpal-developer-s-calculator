class NumberBaseService {
  int parse(String input, int base) {
    return int.parse(input.trim(), radix: base);
  }

  String convert(int value, int base) {
    return value.toRadixString(base).toUpperCase();
  }
}