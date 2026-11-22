import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritosService extends ChangeNotifier {
  FavoritosService(SharedPreferences prefs)
      : _prefs = prefs,
        _ids = (prefs.getStringList(_chave) ?? <String>[]).toSet();

  static const String _chave = 'favoritos_ids';

  final SharedPreferences _prefs;
  final Set<String> _ids;

  bool contem(String id) => _ids.contains(id);

  int get total => _ids.length;

  Future<bool> alternar(String id) async {
    final adicionado = _ids.add(id);
    if (!adicionado) _ids.remove(id);
    notifyListeners();
    await _prefs.setStringList(_chave, _ids.toList());
    return adicionado;
  }
}
