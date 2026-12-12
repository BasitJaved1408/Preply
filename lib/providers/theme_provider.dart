import 'package:flutter/material.dart';
import '../services/storage_service.dart';

class CleoColorOption {
  final String name;
  final Color color;

  const CleoColorOption(this.name, this.color);
}

class ThemeProvider extends ChangeNotifier {
  static const List<CleoColorOption> cleoColorOptions = [
    CleoColorOption('Pure Cloud White (Default)', Color(0xFFFFFFFF)),
    CleoColorOption('Soft Ice Blue', Color(0xFFE0F2FE)),
    CleoColorOption('Mint Mist', Color(0xFFD1FAE5)),
    CleoColorOption('Lavender Cloud', Color(0xFFEDE9FE)),
    CleoColorOption('Warm Cream', Color(0xFFFEF3C7)),
    CleoColorOption('Blush Rose', Color(0xFFFFE4E6)),
    CleoColorOption('Sky Breeze', Color(0xFFBAE6FD)),
    CleoColorOption('Midnight Slate', Color(0xFF334155)),
  ];

  ThemeMode _themeMode = StorageService.themeMode;
  Color _cleoBodyColor = Color(StorageService.cleoBodyColorValue);

  ThemeMode get themeMode => _themeMode;
  Color get cleoBodyColor => _cleoBodyColor;

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await StorageService.setThemeMode(mode);
    notifyListeners();
  }

  Future<void> setCleoBodyColor(Color color) async {
    _cleoBodyColor = color;
    await StorageService.setCleoBodyColor(color.toARGB32());
    notifyListeners();
  }
}
