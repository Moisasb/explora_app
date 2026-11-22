import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_config.dart';

class ApiException implements Exception {
  const ApiException(this.mensagem, {this.statusCode});

  final String mensagem;
  final int? statusCode;

  @override
  String toString() => mensagem;
}

class ApiClient {
  ApiClient({http.Client? client, String? baseUrl})
      : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final http.Client _client;
  final String _baseUrl;

  String? token;

  Uri _uri(String caminho) => Uri.parse('$_baseUrl$caminho');

  Map<String, String> get _cabecalhos => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  Future<dynamic> get(String caminho) {
    return _enviar(() => _client.get(_uri(caminho), headers: _cabecalhos));
  }

  Future<dynamic> post(String caminho, Map<String, dynamic> corpo) {
    return _enviar(
      () => _client.post(
        _uri(caminho),
        headers: _cabecalhos,
        body: jsonEncode(corpo),
      ),
    );
  }

  Future<dynamic> _enviar(Future<http.Response> Function() requisicao) async {
    try {
      final resposta = await requisicao().timeout(ApiConfig.timeout);
      return _tratar(resposta);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        'O servidor demorou para responder. Tente novamente.',
      );
    } catch (_) {
      throw const ApiException(
        'Não foi possível conectar ao servidor. Verifique sua conexão.',
      );
    }
  }

  dynamic _tratar(http.Response resposta) {
    dynamic corpo;
    if (resposta.bodyBytes.isNotEmpty) {
      try {
        corpo = jsonDecode(utf8.decode(resposta.bodyBytes));
      } catch (_) {
        corpo = null;
      }
    }

    final status = resposta.statusCode;
    if (status >= 200 && status < 300) return corpo;

    String? mensagem;
    if (corpo is Map) {
      for (final chave in ['mensagem', 'message', 'erro']) {
        final valor = corpo[chave];
        if (valor is String && valor.isNotEmpty) {
          mensagem = valor;
          break;
        }
      }
    }
    throw ApiException(mensagem ?? _mensagemPadrao(status), statusCode: status);
  }

  String _mensagemPadrao(int status) {
    if (status == 400 || status == 422) return 'Os dados informados são inválidos.';
    if (status == 401) return 'Sessão inválida ou expirada.';
    if (status == 403) return 'Você não tem permissão para esta ação.';
    if (status == 404) return 'Recurso não encontrado.';
    if (status >= 500) return 'Erro no servidor. Tente novamente mais tarde.';
    return 'Erro inesperado (código $status).';
  }
}
