import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/widgets/favourite_button.dart';

class QrGeneratorScreen extends StatefulWidget {
  const QrGeneratorScreen({super.key});

  @override
  State<QrGeneratorScreen> createState() => _QrGeneratorScreenState();
}

class _QrGeneratorScreenState extends State<QrGeneratorScreen> {
  final _controller = TextEditingController();

  String _data = '';
  bool _isSaving = false;
  bool _isSharing = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _generateQr() {
    FocusScope.of(context).unfocus();

    setState(() {
      _data = _controller.text.trim();
    });
  }

  void _clear() {
    _controller.clear();

    setState(() {
      _data = '';
    });
  }

  Future<Uint8List?> _generateQrBytes() async {
    if (_data.isEmpty) return null;

    const double qrSize = 1000;
    const double padding = 80;
    const double totalSize = qrSize + (padding * 2);

    final painter = QrPainter(
      data: _data,
      version: QrVersions.auto,
      gapless: true,
      eyeStyle: const QrEyeStyle(
        eyeShape: QrEyeShape.square,
        color: Colors.black,
      ),
      dataModuleStyle: const QrDataModuleStyle(
        dataModuleShape: QrDataModuleShape.square,
        color: Colors.black,
      ),
    );

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    // White background
    canvas.drawRect(
      const Rect.fromLTWH(
        0,
        0,
        totalSize,
        totalSize,
      ),
      Paint()..color = Colors.white,
    );

    // Add white space around the QR code.
    canvas.translate(padding, padding);

    // Draw QR
    painter.paint(
      canvas,
      const Size(qrSize, qrSize),
    );

    final picture = recorder.endRecording();

    final image = await picture.toImage(
      totalSize.toInt(),
      totalSize.toInt(),
    );

    final byteData = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );

    return byteData?.buffer.asUint8List();
  }

  Future<void> _saveQr() async {
    if (_data.isEmpty || _isSaving || _isSharing) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final bytes = await _generateQrBytes();

      if (bytes == null) {
        throw Exception('Could not generate QR image.');
      }

      final result = await ImageGallerySaverPlus.saveImage(
        bytes,
        quality: 100,
        name: 'dev_pal_qr_${DateTime.now().millisecondsSinceEpoch}',
      );

      if (!mounted) return;

      final success = result is Map && result['isSuccess'] == true;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'QR code saved to gallery.'
                : 'Could not save QR code.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to save QR code.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Future<void> _shareQr() async {
    if (_data.isEmpty || _isSaving || _isSharing) return;

    setState(() {
      _isSharing = true;
    });

    try {
      final bytes = await _generateQrBytes();

      if (bytes == null) {
        throw Exception('Could not generate QR image.');
      }

      final file = XFile.fromData(
        bytes,
        mimeType: 'image/png',
        name: 'dev_pal_qr.png',
      );

      await SharePlus.instance.share(
        ShareParams(
          files: [file],
          text: 'QR code generated with Dev Pal',
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to share QR code.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSharing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Generator'),
        actions: [
          FavoriteButton(
            toolId: 'qr_generator',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () {
            FocusScope.of(context).unfocus();
          },
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Generate QR Code',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  'Enter text or a URL to generate a QR code.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 24),

                TextField(
                  controller: _controller,
                  minLines: 4,
                  maxLines: 8,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    labelText: 'Content',
                    hintText: 'Enter text, URL, or any data...',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    suffixIcon: _controller.text.isNotEmpty
                        ? IconButton(
                            tooltip: 'Clear',
                            onPressed: _clear,
                            icon: const Icon(Icons.clear_rounded),
                          )
                        : null,
                  ),
                  onChanged: (_) {
                    setState(() {});
                  },
                ),

                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _controller.text.trim().isEmpty
                        ? null
                        : _generateQr,
                    icon: const Icon(Icons.qr_code_2_rounded),
                    label: const Text('Generate QR Code'),
                  ),
                ),

                if (_data.isNotEmpty) ...[
                  const SizedBox(height: 32),

                  Text(
                    'Preview',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: QrImageView(
                            data: _data,
                            version: QrVersions.auto,
                            size: 240,
                            backgroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Save / Share
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed:
                              (_isSaving || _isSharing) ? null : _saveQr,
                          icon: _isSaving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(
                                  Icons.download_rounded,
                                ),
                          label: Text(
                            _isSaving ? 'Saving...' : 'Save',
                          ),
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: FilledButton.icon(
                          onPressed:
                              (_isSaving || _isSharing) ? null : _shareQr,
                          icon: _isSharing
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(
                                  Icons.share_rounded,
                                ),
                          label: Text(
                            _isSharing ? 'Sharing...' : 'Share',
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  Text(
                    'Encoded data',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: SelectableText(_data),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
