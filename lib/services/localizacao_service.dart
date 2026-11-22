import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

enum PermissaoLocal { negada, bloqueada, concedida }

class PosicaoLocal {
  const PosicaoLocal(this.latitude, this.longitude);

  final double latitude;
  final double longitude;
}

abstract class ProvedorLocalizacao {
  Future<bool> servicoAtivo();
  Future<PermissaoLocal> permissao();
  Future<PermissaoLocal> pedirPermissao();
  Future<PosicaoLocal> posicaoAtual();
  Future<void> abrirConfiguracoesApp();
  Future<void> abrirConfiguracoesLocalizacao();
}

enum EstadoLocalizacao {
  naoIniciado,
  carregando,
  disponivel,
  semPermissao,
  bloqueada,
  servicoDesativado,
  erro,
}

class LocalizacaoService extends ChangeNotifier {
  LocalizacaoService(this._provedor, {http.Client? cliente})
      : _cliente = cliente ?? http.Client();

  final ProvedorLocalizacao _provedor;
  final http.Client _cliente;

  EstadoLocalizacao _estado = EstadoLocalizacao.naoIniciado;
  PosicaoLocal? _posicao;
  String? _nome;

  EstadoLocalizacao get estado => _estado;
  PosicaoLocal? get posicao => _posicao;
  String? get nome => _nome;

  String get descricaoDoLocal {
    final p = _posicao;
    if (p == null) return '';
    return _nome ??
        '${p.latitude.toStringAsFixed(3)}, ${p.longitude.toStringAsFixed(3)}';
  }

  Future<void> iniciar() async {
    try {
      if (!await _provedor.servicoAtivo()) {
        _definir(EstadoLocalizacao.servicoDesativado);
        return;
      }
      final permissao = await _provedor.permissao();
      if (permissao == PermissaoLocal.concedida) {
        await _obter();
      } else {
        _definir(
          permissao == PermissaoLocal.bloqueada
              ? EstadoLocalizacao.bloqueada
              : EstadoLocalizacao.semPermissao,
        );
      }
    } catch (_) {
      _definir(EstadoLocalizacao.erro);
    }
  }

  Future<void> solicitar() async {
    try {
      if (!await _provedor.servicoAtivo()) {
        _definir(EstadoLocalizacao.servicoDesativado);
        return;
      }
      var permissao = await _provedor.permissao();
      if (permissao == PermissaoLocal.negada) {
        permissao = await _provedor.pedirPermissao();
      }
      switch (permissao) {
        case PermissaoLocal.concedida:
          await _obter();
        case PermissaoLocal.bloqueada:
          _definir(EstadoLocalizacao.bloqueada);
        case PermissaoLocal.negada:
          _definir(EstadoLocalizacao.semPermissao);
      }
    } catch (_) {
      _definir(EstadoLocalizacao.erro);
    }
  }

  Future<void> abrirConfiguracoes() async {
    try {
      if (_estado == EstadoLocalizacao.servicoDesativado) {
        await _provedor.abrirConfiguracoesLocalizacao();
      } else {
        await _provedor.abrirConfiguracoesApp();
      }
    } catch (_) {
      return;
    }
  }

  Future<void> _obter() async {
    _definir(EstadoLocalizacao.carregando);
    try {
      final posicao = await _provedor.posicaoAtual();
      _posicao = posicao;
      _nome = null;
      _definir(EstadoLocalizacao.disponivel);
      final nome = await _nomeDoLocal(posicao);
      if (nome != null && identical(_posicao, posicao)) {
        _nome = nome;
        notifyListeners();
      }
    } catch (_) {
      _definir(EstadoLocalizacao.erro);
    }
  }

  void _definir(EstadoLocalizacao novo) {
    _estado = novo;
    notifyListeners();
  }

  Future<String?> _nomeDoLocal(PosicaoLocal p) async {
    try {
      final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
        'format': 'jsonv2',
        'lat': '${p.latitude}',
        'lon': '${p.longitude}',
        'zoom': '10',
        'accept-language': 'pt-BR',
      });
      final resposta = await _cliente
          .get(uri, headers: {'User-Agent': 'com.example.explora_app'})
          .timeout(const Duration(seconds: 8));
      if (resposta.statusCode != 200) return null;

      final dados = jsonDecode(utf8.decode(resposta.bodyBytes));
      final endereco = dados is Map ? dados['address'] : null;
      if (endereco is! Map) return null;

      String? texto(String chave) {
        final valor = endereco[chave];
        return valor is String && valor.isNotEmpty ? valor : null;
      }

      final cidade = texto('city') ??
          texto('town') ??
          texto('village') ??
          texto('municipality') ??
          texto('county');
      final codigo = texto('ISO3166-2-lvl4');
      final uf = codigo != null && codigo.contains('-')
          ? codigo.split('-').last
          : texto('state');

      if (cidade == null) return uf;
      return uf == null ? cidade : '$cidade, $uf';
    } catch (_) {
      return null;
    }
  }

  double? distanciaKm(double? latitude, double? longitude) {
    final origem = _posicao;
    if (origem == null || latitude == null || longitude == null) return null;

    double rad(double graus) => graus * math.pi / 180;
    final dLat = rad(latitude - origem.latitude);
    final dLon = rad(longitude - origem.longitude);
    final sLat = math.sin(dLat / 2);
    final sLon = math.sin(dLon / 2);
    final a = sLat * sLat +
        math.cos(rad(origem.latitude)) * math.cos(rad(latitude)) * sLon * sLon;
    return 2 * 6371.0 * math.asin(math.min(1.0, math.sqrt(a)));
  }

  static String formatarDistancia(double km) {
    if (km < 1) return '${(km * 1000).round()} m';
    if (km < 10) return '${km.toStringAsFixed(1).replaceAll('.', ',')} km';
    return '${km.round()} km';
  }
}
