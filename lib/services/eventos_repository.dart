import '../data/eventos_demo.dart';
import '../models/evento.dart';
import 'api_client.dart';

class ResultadoEventos {
  const ResultadoEventos(this.eventos, {required this.demonstrativo});

  final List<Evento> eventos;

  final bool demonstrativo;
}

class EventosRepository {
  EventosRepository(this._api);

  final ApiClient _api;

  Future<ResultadoEventos> buscar() async {
    try {
      final resposta = await _api.get('/eventos');

      List<dynamic>? lista;
      if (resposta is List) {
        lista = resposta;
      } else if (resposta is Map && resposta['eventos'] is List) {
        lista = resposta['eventos'] as List<dynamic>;
      }
      if (lista == null) {
        throw const ApiException('Resposta inesperada do servidor.');
      }

      final eventos = lista
          .whereType<Map>()
          .map((item) => Evento.fromJson(Map<String, dynamic>.from(item)))
          .toList();
      return ResultadoEventos(eventos, demonstrativo: false);
    } catch (_) {
      return const ResultadoEventos(eventosDemonstrativos, demonstrativo: true);
    }
  }
}
