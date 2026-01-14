import 'dart:io';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:screenshot/screenshot.dart';

import '../providers/booth_provider.dart';
import '../providers/printer_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/strip_view.dart';

class PreviewScreen extends StatefulWidget {
  const PreviewScreen({super.key, required this.photos});

  final List<XFile> photos;

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  final ScreenshotController _screenshotController = ScreenshotController();
  bool _isProcessing = false;
  String? _error;

  Future<void> _captureAndPrint() async {
    setState(() {
      _isProcessing = true;
      _error = null;
    });

    final printer = context.read<PrinterProvider>();
    try {
      final bytes = await _screenshotController.capture(
        pixelRatio: 2.0,
      );
      if (bytes == null) {
        throw Exception('Gagal mengambil screenshot strip');
      }
      await printer.printBytes(Uint8List.fromList(bytes), copies: 2);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cetak dikirim (2 copy)')),
      );
      // Kembali ke home setelah print
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return;
      final booth = context.read<BoothProvider>();
      booth.resetMultiPhoto();
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e) {
      _error = e.toString();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal cetak: $_error')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  void _onRetake() {
    final booth = context.read<BoothProvider>();
    booth.resetMultiPhoto();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final photoFiles = widget.photos.map((x) => File(x.path)).toList();
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Center(
                  child: Screenshot(
                    controller: _screenshotController,
                    child: StripView(
                      photoFiles: photoFiles,
                      footerText: settings.footerText,
                      logoPath: settings.logoPath,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (_isProcessing)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    children: [
                      CircularProgressIndicator(color: Colors.white),
                      SizedBox(height: 8),
                      Text(
                        'Memproses & mencetak...',
                        style: TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: Colors.redAccent),
                    textAlign: TextAlign.center,
                  ),
                ),
              if (!_isProcessing)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _onRetake,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Ambil Ulang'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey[800],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: _captureAndPrint,
                        icon: const Icon(Icons.print),
                        label: const Text('Cetak'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

