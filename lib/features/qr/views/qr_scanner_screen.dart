
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/widgets/favourite_button.dart';

class QrScannerScreen extends ConsumerStatefulWidget {
  const QrScannerScreen({super.key});

  @override
  ConsumerState<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends ConsumerState<QrScannerScreen> {
  final MobileScannerController _scannerController =
      MobileScannerController();

  final ImagePicker _imagePicker = ImagePicker();

  String? _scannedData;

  bool _hasScanned = false;
  bool _isGalleryScanning = false;

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_hasScanned || _isGalleryScanning) return;

    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;

      if (value != null && value.isNotEmpty) {
        setState(() {
          _scannedData = value;
          _hasScanned = true;
        });

        _scannerController.stop();
        break;
      }
    }
  }

  Future<void> _scanFromGallery() async {
    if (_isGalleryScanning) return;

    setState(() {
      _isGalleryScanning = true;
    });

    try {
      await _scannerController.stop();

      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
      );

      if (image == null) {
        await _scannerController.start();
        return;
      }

      final BarcodeCapture? capture =
          await _scannerController.analyzeImage(image.path);

      if (!mounted) return;

      if (capture != null && capture.barcodes.isNotEmpty) {
        String? result;

        for (final barcode in capture.barcodes) {
          final value = barcode.rawValue;

          if (value != null && value.isNotEmpty) {
            result = value;
            break;
          }
        }

        if (result != null) {
          setState(() {
            _scannedData = result;
            _hasScanned = true;
          });

          return;
        }
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No QR code found in this image.'),
        ),
      );

      await _scannerController.start();
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not scan this image.'),
        ),
      );

      await _scannerController.start();
    } finally {
      if (mounted) {
        setState(() {
          _isGalleryScanning = false;
        });
      }
    }
  }

  Future<void> _copyResult() async {
    if (_scannedData == null) return;

    await Clipboard.setData(
      ClipboardData(text: _scannedData!),
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Copied to clipboard.'),
      ),
    );
  }

  Future<void> _shareResult() async {
    if (_scannedData == null) return;

    await SharePlus.instance.share(
      ShareParams(
        text: _scannedData!,
      ),
    );
  }

  Future<void> _scanAgain() async {
    setState(() {
      _scannedData = null;
      _hasScanned = false;
    });

    await _scannerController.start();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Scanner'),
        actions: [
          FavoriteButton(
            toolId: 'qr_scanner',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Scan QR Code',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                'Scan using your camera or select an image from your gallery.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 20),

              // CAMERA SCANNER
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: SizedBox(
                  width: double.infinity,
                  height: 360,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      MobileScanner(
                        controller: _scannerController,
                        onDetect: _onDetect,
                      ),

                      // Scanner frame
                      IgnorePointer(
                        child: Center(
                          child: Container(
                            width: 230,
                            height: 230,
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Colors.white,
                                width: 3,
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        ),
                      ),

                      // Flashlight
                      Positioned(
                        bottom: 16,
                        right: 16,
                        child: ValueListenableBuilder<MobileScannerState>(
                          valueListenable: _scannerController,
                          builder: (context, state, child) {
                            final torchAvailable =
                                state.torchState != TorchState.unavailable;

                            if (!torchAvailable) {
                              return const SizedBox.shrink();
                            }

                            final torchOn =
                                state.torchState == TorchState.on;

                            return Material(
                              color: Colors.black54,
                              shape: const CircleBorder(),
                              child: IconButton(
                                tooltip: torchOn
                                    ? 'Turn off flashlight'
                                    : 'Turn on flashlight',
                                onPressed: () {
                                  _scannerController.toggleTorch();
                                },
                                icon: Icon(
                                  torchOn
                                      ? Icons.flash_on_rounded
                                      : Icons.flash_off_rounded,
                                  color: Colors.white,
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      // Gallery loading overlay
                      if (_isGalleryScanning)
                        Container(
                          color: Colors.black54,
                          child: const Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircularProgressIndicator(
                                  color: Colors.white,
                                ),
                                SizedBox(height: 12),
                                Text(
                                  'Scanning image...',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // GALLERY BUTTON
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed:
                      (_isGalleryScanning || _hasScanned)
                          ? null
                          : _scanFromGallery,
                  icon: _isGalleryScanning
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(
                          Icons.photo_library_rounded,
                        ),
                  label: Text(
                    _isGalleryScanning
                        ? 'Scanning Image...'
                        : 'Scan from Gallery',
                  ),
                ),
              ),

              const SizedBox(height: 12),

              if (_scannedData == null)
                Center(
                  child: Text(
                    'Point your camera at a QR code',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),

              // RESULT
              if (_scannedData != null) ...[
                const SizedBox(height: 12),

                Text(
                  'Scan Result',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 10),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: SelectableText(
                    _scannedData!,
                    style: theme.textTheme.bodyLarge,
                  ),
                ),

                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _copyResult,
                        icon: const Icon(Icons.copy_rounded),
                        label: const Text('Copy'),
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _shareResult,
                        icon: const Icon(Icons.share_rounded),
                        label: const Text('Share'),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                    onPressed: _scanAgain,
                    icon: const Icon(
                      Icons.qr_code_scanner_rounded,
                    ),
                    label: const Text('Scan Again'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

