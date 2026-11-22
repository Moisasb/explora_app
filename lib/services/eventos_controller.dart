import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/evento.dart';
import 'eventos_repository.dart';

class EventosController extends ChangeNotifier {
  EventosController(this._repositorio, this._prefs) {
    _usuario = _lerEventos(_prefs.getString(_chaveUsuario));
    _editados = {
      for (final e in _lerEventos(_prefs.getString(_chaveEditados))) e.id: e,
    };
    _excluidos =
        (_prefs.getStringList(_chaveExcluidos) ?? const <String>[]).toSet();
    _recompor();
  }

  static const String _chaveUsuario = 'eventos_usuario';
  static const String _chaveEditados = 'eventos_editados';
  static const String _chaveExcluidos = 'eventos_excluidos';

  final EventosRepository _repositorio;
  final SharedPreferences _prefs;

  List<Evento> _base = const [];
  List<Evento> _usuario = const [];
  Map<String, Evento> _editados = const {};
  Set<String> _excluidos = const {};
  List<Evento> _eventos = const [];

  bool _carregando = true;
  bool _demonstrativo = false;
  bool _emAndamento = false;

  List<Evento> get eventos => _eventos;

  bool get carregando => _carregando;

  bool get demonstrativo => _demonstrativo;

  bool get temAlteracoesNosOriginais =>
      _editados.isNotEmpty || _excluidos.isNotEmpty;

  bool ehDoUsuario(String id) => _usuario.any((e) => e.id == id);

  Evento? porId(String id) {
    for (final evento in _eventos) {
      if (evento.id == id) return evento;
    }
    return null;
  }

  Future<void> carregar() async {
    if (_emAndamento) return;
    _emAndamento = true;
    try {
      final resultado = await _repositorio.buscar();
      _base = resultado.eventos;
      _demonstrativo = resultado.demonstrativo;
      _recompor();
    } finally {
      _carregando = false;
      _emAndamento = false;
      notifyListeners();
    }
  }

  Future<void> criar(Evento evento) async {
    _usuario = [..._usuario, evento];
    await _aplicar();
  }

  Future<void> atualizar(Evento evento) async {
    if (ehDoUsuario(evento.id)) {
      _usuario = [for (final e in _usuario) e.id == evento.id ? evento : e];
    } else {
      _editados = {..._editados, evento.id: evento};
    }
    await _aplicar();
  }

  Future<bool> excluir(Evento evento) async {
    final doUsuario = ehDoUsuario(evento.id);
    if (doUsuario) {
      _usuario = _usuario.where((e) => e.id != evento.id).toList();
    } else {
      _excluidos = {..._excluidos, evento.id};
    }
    await _aplicar();
    return doUsuario;
  }

  Future<void> restaurar(Evento evento, {required bool doUsuario}) async {
    if (doUsuario) {
      _usuario = [..._usuario, evento];
    } else {
      _excluidos = _excluidos.where((id) => id != evento.id).toSet();
    }
    await _aplicar();
  }

  Future<void> restaurarOriginais() async {
    _editados = const {};
    _excluidos = const {};
    await _aplicar();
  }

  Future<void> _aplicar() async {
    _recompor();
    notifyListeners();
    await _salvar();
  }

  void _recompor() {
    final originais = [
      for (final e in _base)
        if (!_excluidos.contains(e.id)) _editados[e.id] ?? e,
    ];
    _eventos = [..._usuario.reversed, ...originais];
  }

  Future<void> _salvar() async {
    await _prefs.setString(
      _chaveUsuario,
      jsonEncode([for (final e in _usuario) e.toJson()]),
    );
    await _prefs.setString(
      _chaveEditados,
      jsonEncode([for (final e in _editados.values) e.toJson()]),
    );
    await _prefs.setStringList(_chaveExcluidos, _excluidos.toList());
  }

  static List<Evento> _lerEventos(String? texto) {
    if (texto == null || texto.isEmpty) return const [];
    try {
      final dados = jsonDecode(texto);
      if (dados is! List) return const [];
      return [
        for (final item in dados.whereType<Map>())
          Evento.fromJson(Map<String, dynamic>.from(item)),
      ];
    } catch (_) {
      return const [];
    }
  }
}
