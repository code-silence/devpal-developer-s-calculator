import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/color_service.dart';

final colorViewModelProvider =
    NotifierProvider<ColorViewModel, ColorState>(
  ColorViewModel.new,
);

class ColorState {
  final Color color;
  final String hex;
  final String rgb;
  final String hsl;
  final String argb;
  final String flutterColor;

  const ColorState({
    required this.color,
    required this.hex,
    required this.rgb,
    required this.hsl,
    required this.argb,
    required this.flutterColor,
  });

  factory ColorState.fromColor(Color color) {
    final service = ColorService();

    return ColorState(
      color: color,
      hex: service.hex(color),
      rgb: service.rgb(color),
      hsl: service.hsl(color),
      argb: service.argb(color),
      flutterColor: service.flutterColor(color),
    );
  }
}

class ColorViewModel extends Notifier<ColorState> {
  @override
  ColorState build() {
    return ColorState.fromColor(Colors.blue);
  }

  void updateColor(Color color) {
    state = ColorState.fromColor(color);
  }
}