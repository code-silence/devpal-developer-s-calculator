class UrlService {
  String encode(String input) {
    return Uri.encodeComponent(input);
  }

  String decode(String input) {
    return Uri.decodeComponent(input);
  }
}