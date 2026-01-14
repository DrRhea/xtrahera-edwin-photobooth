import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const _footerKey = 'footer_text';
  static const _logoKey = 'logo_path';

  Future<void> saveFooterText(String text) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_footerKey, text);
  }

  Future<String?> loadFooterText() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_footerKey);
  }

  Future<void> saveLogoPath(String? path) async {
    final prefs = await SharedPreferences.getInstance();
    if (path == null || path.isEmpty) {
      await prefs.remove(_logoKey);
    } else {
      await prefs.setString(_logoKey, path);
    }
  }

  Future<String?> loadLogoPath() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_logoKey);
  }
}

