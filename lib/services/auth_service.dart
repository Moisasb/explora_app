// ignore_for_file: prefer_initializing_formals
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/usuario.dart';
import 'api_client.dart';

class AuthService extends ChangeNotifier {
  AuthService({required SharedPreferences prefs, required ApiClient api})
      : _prefs = prefs,
        _api = api;

  static const String _chaveToken = 'auth_token';
  static const String _chaveUsuario = 'auth_usuario';

  final SharedPreferences _prefs;
  final ApiClient _api;

  Usuario? _usuario;

  Usuario? get usuario => _usuario;
  bool get autenticado => _usuario != null;

  Future<void> carregarSessao() async {
    final token = _prefs.getString(_chaveToken);
    final usuarioJson = _prefs.getString(_chaveUsuario);
    if (token == null || usuarioJson == null) return;

    try {
      final dados = jsonDecode(usuarioJson) as Map<String, dynamic>;
      _usuario = Usuario.fromJson(dados);
      _api.token = token;
    } catch (_) {
      await _limparSessao();
      return;
    }
    notifyListeners();
    unawaited(_validarSessao());
  }

  Future<void> entrar({required String email, required String senha}) async {
    try {
      final resposta = await _api.post('/auth/login', {
        'email': email.trim(),
        'senha': senha,
      });
      await _iniciarSessao(resposta);
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        throw const ApiException('E-mail ou senha incorretos.', statusCode: 401);
      }
      rethrow;
    }
  }

  Future<void> cadastrar({
    required String nome,
    required String email,
    required String senha,
  }) async {
    try {
      final resposta = await _api.post('/auth/register', {
        'nome': nome.trim(),
        'email': email.trim(),
        'senha': senha,
      });
      await _iniciarSessao(resposta);
    } on ApiException catch (e) {
      if (e.statusCode == 409) {
        throw const ApiException(
          'Este e-mail já está cadastrado.',
          statusCode: 409,
        );
      }
      rethrow;
    }
  }

  Future<void> sair() async {
    await _limparSessao();
    notifyListeners();
  }

  Future<void> _iniciarSessao(dynamic resposta) async {
    if (resposta is! Map ||
        resposta['token'] is! String ||
        resposta['usuario'] is! Map) {
      throw const ApiException('Resposta inesperada do servidor.');
    }

    final token = resposta['token'] as String;
    final usuario = Usuario.fromJson(
      Map<String, dynamic>.from(resposta['usuario'] as Map),
    );

    _api.token = token;
    _usuario = usuario;
    await _prefs.setString(_chaveToken, token);
    await _prefs.setString(_chaveUsuario, jsonEncode(usuario.toJson()));
    notifyListeners();
  }

  Future<void> _validarSessao() async {
    try {
      final resposta = await _api.get('/auth/me');
      if (resposta is Map) {
        final dados = resposta['usuario'] is Map ? resposta['usuario'] : resposta;
        _usuario = Usuario.fromJson(Map<String, dynamic>.from(dados as Map));
        await _prefs.setString(_chaveUsuario, jsonEncode(_usuario!.toJson()));
        notifyListeners();
      }
    } on ApiException catch (e) {
      if (e.statusCode == 401) await sair();
    }
  }

  Future<void> _limparSessao() async {
    _api.token = null;
    _usuario = null;
    await _prefs.remove(_chaveToken);
    await _prefs.remove(_chaveUsuario);
  }
}
