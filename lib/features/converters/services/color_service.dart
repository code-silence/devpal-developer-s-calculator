import 'package:flutter/material.dart';

class ColorService {
  int _red(Color color) => (color.r * 255).round();
  int _green(Color color) => (color.g * 255).round();
  int _blue(Color color) => (color.b * 255).round();
  int _alpha(Color color) => (color.a * 255).round();

  String hex(Color color) {
    return '#'
        '${_red(color).toRadixString(16).padLeft(2, '0')}'
        '${_green(color).toRadixString(16).padLeft(2, '0')}'
        '${_blue(color).toRadixString(16).padLeft(2, '0')}'
        .toUpperCase();
  }

  String rgb(Color color) {
    return '${_red(color)}, '
        '${_green(color)}, '
        '${_blue(color)}';
  }

  String hsl(Color color) {
    final hsl = HSLColor.fromColor(color);

    return '${hsl.hue.round()}°, '
        '${(hsl.saturation * 100).round()}%, '
        '${(hsl.lightness * 100).round()}%';
  }

  String argb(Color color) {
    return '${_alpha(color).toRadixString(16).padLeft(2, '0')}'
        '${_red(color).toRadixString(16).padLeft(2, '0')}'
        '${_green(color).toRadixString(16).padLeft(2, '0')}'
        '${_blue(color).toRadixString(16).padLeft(2, '0')}'
        .toUpperCase();
  }

  String flutterColor(Color color) {
    return 'Color(0x${argb(color)})';
  }
}