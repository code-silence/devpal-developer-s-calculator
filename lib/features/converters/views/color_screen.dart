import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/copy_button.dart';
import '../../../core/widgets/tool_page.dart';
import '../../../core/widgets/tool_section.dart';
import '../view_models/color_view_model.dart';

class ColorScreen extends ConsumerWidget {
  const ColorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(colorViewModelProvider);

    return ToolPage(
      title: 'Color Converter',
      description: 'Pick a color and view its developer color formats.',
      toolId: 'color_converter',

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ToolSection(
            title: 'Color Picker',
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ColorPicker(
                color: state.color,
                onColorChanged: (color) {
                  ref.read(colorViewModelProvider.notifier).updateColor(color);
                },
                pickersEnabled: const {
                  ColorPickerType.wheel: true,
                  ColorPickerType.primary: false,
                  ColorPickerType.accent: false,
                  ColorPickerType.both: false,
                  ColorPickerType.bw: false,
                  ColorPickerType.custom: false,
                },
                wheelDiameter: 220,
                enableOpacity: true,
                showColorCode: true,
                colorCodeHasColor: true,
                heading: const Text('Select color'),
                wheelSubheading: const Text('Choose hue and shade'),
              ),
            ),
          ),

          const SizedBox(height: 24),

          ToolSection(
            title: 'Selected Color',
            child: Container(
              height: 80,
              width: double.infinity,
              decoration: BoxDecoration(
                color: state.color,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline,
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),

          ToolSection(
            title: 'Color Codes',
            child: Column(
              children: [
                _ColorOutput(label: 'HEX', value: state.hex),
                _ColorOutput(label: 'RGB', value: state.rgb),
                _ColorOutput(label: 'HSL', value: state.hsl),
                _ColorOutput(label: 'ARGB', value: state.argb),
                _ColorOutput(label: 'Flutter', value: state.flutterColor),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ColorOutput extends StatelessWidget {
  final String label;
  final String value;

  const _ColorOutput({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(
                    context,
                  ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                SelectableText(value),
              ],
            ),
          ),
          CopyButton(text: value),
        ],
      ),
    );
  }
}
