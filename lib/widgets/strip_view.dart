import 'dart:io';

import 'package:flutter/material.dart';

class StripView extends StatelessWidget {
  const StripView({
    super.key,
    this.photoFile,
    this.photoFiles,
    required this.footerText,
    this.logoPath,
  });

  final File? photoFile;
  final List<File>? photoFiles;
  final String footerText;
  final String? logoPath;

  @override
  Widget build(BuildContext context) {
    assert(
      (photoFile != null && photoFiles == null) ||
          (photoFile == null && photoFiles != null && photoFiles!.isNotEmpty),
      'Harus menyediakan photoFile atau photoFiles',
    );
    final photos = photoFiles ?? (photoFile != null ? [photoFile!] : []);
    return AspectRatio(
      aspectRatio: 3 / 4,
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Column(
          children: [
            _Header(logoPath: logoPath),
            const SizedBox(height: 8),
            Expanded(
              child: _buildPhotoArea(photos),
            ),
            const SizedBox(height: 8),
            _Footer(text: footerText),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoArea(List<File> photos) {
    if (photos.length == 1) {
      // Single photo (legacy support)
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(
          photos.first,
          fit: BoxFit.cover,
          width: double.infinity,
        ),
      );
    } else {
      // Multiple photos - kolase vertikal
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Column(
          children: photos.map((file) {
            final index = photos.indexOf(file);
            return Expanded(
              child: Container(
                margin: EdgeInsets.only(
                  bottom: index < photos.length - 1 ? 4 : 0,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Image.file(
                    file,
                    fit: BoxFit.cover,
                    width: double.infinity,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      );
    }
  }
}

class _Header extends StatelessWidget {
  const _Header({this.logoPath});

  final String? logoPath;

  @override
  Widget build(BuildContext context) {
    final hasLogo = logoPath != null && logoPath!.isNotEmpty;
    return SizedBox(
      height: 80,
      child: hasLogo
          ? Image(
              image: FileImage(File(logoPath!)),
              fit: BoxFit.contain,
            )
          : Image.asset(
              'assets/default_logo.png',
              fit: BoxFit.contain,
            ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.black12),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

