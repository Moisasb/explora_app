import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TemaService extends ChangeNotifier {
  TemaService(SharedPreferences prefs)
      : _prefs = prefs,
        _modo = _ler(prefs.getString(_chave));

  static const String _chave = 'tema_modo';

  final SharedPreferences _prefs;
  ThemeMode _modo;

  ThemeMode get modo => _modo;

  Future<void> definir(ThemeMode novo) async {
    if (novo == _modo) return;
    _modo = novo;
    notifyListeners();
    await _prefs.setString(_chave, _nome(novo));
  }

  static ThemeMode _ler(String? valor) {
    switch (valor) {
      case 'claro':
        return ThemeMode.light;
      case 'escuro':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  static String _nome(ThemeMode modo) {
    switch (modo) {
      case ThemeMode.light:
        return 'claro';
      case ThemeMode.dark:
        return 'escuro';
      case ThemeMode.system:
        return 'automatico';
    }
  }
}
