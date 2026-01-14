import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/booth_provider.dart';
import '../providers/settings_provider.dart';
import '../services/sound_service.dart';
import 'preview_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final SoundService _soundService;

  @override
  void initState() {
    super.initState();
    _soundService = SoundService();
  }

  @override
  void dispose() {
    _soundService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final targetWidth = constraints.maxWidth * 0.9;
            final maxContentWidth = targetWidth.clamp(320.0, 520.0);
            return Center(
              child: SizedBox(
                width: maxContentWidth,
                child: Consumer<BoothProvider>(
                  builder: (context, booth, _) {
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        AspectRatio(
                          aspectRatio: 3 / 4,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: _buildCameraArea(context, booth),
                          ),
                        ),
                        if (booth.isCountingDown)
                          Positioned.fill(
                            child: Container(
                              color: Colors.black45,
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      booth.countdown.toString(),
                                      style: const TextStyle(
                                        fontSize: 72,
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    if (booth.isMultiPhotoMode)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 16),
                                        child: Text(
                                          'Foto ${booth.currentPhotoIndex}/${booth.totalPhotos}',
                                          style: const TextStyle(
                                            fontSize: 18,
                                            color: Colors.white70,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        if (!booth.isCountingDown && !booth.isMultiPhotoMode)
                          Positioned.fill(
                            child: Center(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                    horizontal: 18,
                                  ),
                                  backgroundColor: Colors.black.withOpacity(.6),
                                  foregroundColor: Colors.white,
                                  textStyle: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                onPressed: () => _onStart(context),
                                child: const Text('Tap untuk Mulai'),
                              ),
                            ),
                          ),
                        // Flash Toggle Button
                        if (!booth.isCountingDown)
                          Positioned(
                            top: 8,
                            left: 8,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.5),
                                shape: BoxShape.circle,
                              ),
                              child: IconButton(
                                icon: Icon(
                                  booth.flashEnabled
                                      ? Icons.flash_on
                                      : Icons.flash_off,
                                  color: booth.flashEnabled
                                      ? Colors.yellow
                                      : Colors.white,
                                ),
                                onPressed: () => booth.toggleFlash(),
                                tooltip: booth.flashEnabled
                                    ? 'Matikan Flash'
                                    : 'Nyalakan Flash',
                              ),
                            ),
                          ),
                        // Settings Button
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Opacity(
                            opacity: 0.2,
                            child: IconButton(
                              icon: const Icon(Icons.settings),
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const SettingsScreen(),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCameraArea(BuildContext context, BoothProvider booth) {
    final controller = booth.controller;
    if (booth.isInitializing) {
      return const ColoredBox(
        color: Colors.black12,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (controller != null && controller.value.isInitialized) {
      return CameraPreview(controller);
    }
    return ColoredBox(
      color: Colors.black12,
      child: Center(
        child: Text(
          'Kamera belum siap',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
    );
  }

  Future<void> _onStart(BuildContext context) async {
    final booth = context.read<BoothProvider>();
    final settings = context.read<SettingsProvider>();
    try {
      // Ambil 3 foto berturut-turut
      final photos = await booth.startMultiPhotoCapture(
        onCountdown: (count) {
          // Play sound untuk countdown (3, 2, 1)
          if (count > 0) {
            _soundService.playBeep();
          }
        },
        onPhotoTaken: (current, total) {
          // Play sound untuk capture
          _soundService.playCaptureSound();
        },
      );

      if (photos.isEmpty || photos.length < booth.totalPhotos) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal mengambil foto')),
        );
        booth.resetMultiPhoto();
        return;
      }

      if (!context.mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => PreviewScreen(photos: photos),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Terjadi error: $e')),
      );
      booth.resetMultiPhoto();
    } finally {
      // Pastikan footer terbaru tersimpan
      await settings.load();
    }
  }
}

