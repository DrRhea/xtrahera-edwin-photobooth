import 'package:flutter/foundation.dart';

import '../services/storage_service.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._storage);

  final StorageService _storage;

  String _footerText = 'Terima kasih!';
  String? _logoPath;
  bool _isLoading = true;

  String get footerText => _footerText;
  String? get logoPath => _logoPath;
  bool get isLoading => _isLoading;

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    _footerText = await _storage.loadFooterText() ?? _footerText;
    _logoPath = await _storage.loadLogoPath();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateFooter(String text) async {
    _footerText = text;
    notifyListeners();
    await _storage.saveFooterText(text);
  }

  Future<void> updateLogoPath(String? path) async {
    _logoPath = path;
    notifyListeners();
    await _storage.saveLogoPath(path);
  }

  Future<void> resetLogo() async {
    await updateLogoPath(null);
  }
}

