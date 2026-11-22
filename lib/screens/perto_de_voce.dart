import 'package:flutter/material.dart';

import '../models/evento.dart';
import '../services/eventos_controller.dart';
import '../services/favoritos_service.dart';
import '../services/localizacao_service.dart';
import '../theme.dart';
import '../widgets.dart';
import 'detalhes_evento_screen.dart';

class PertoDeVoce extends StatelessWidget {
  const PertoDeVoce({
    super.key,
    required this.localizacao,
    required this.eventos,
    required this.favoritos,
    required this.onVerTodos,
    required this.onCriar,
  });

  final LocalizacaoService localizacao;
  final EventosController eventos;
  final FavoritosService favoritos;
  final VoidCallback onVerTodos;
  final VoidCallback onCriar;

  List<_Proximo> _proximos() {
    final itens = [
      for (final e in eventos.eventos)
        _Proximo(e, localizacao.distanciaKm(e.latitude, e.longitude)),
    ];
    if (localizacao.posicao != null) {
      itens.sort((a, b) {
        final da = a.km;
        final db = b.km;
        if (da == null && db == null) return 0;
        if (da == null) return 1;
        if (db == null) return -1;
        return da.compareTo(db);
      });
    }
    return itens.take(8).toList();
  }

  String _textoFaixa() {
    switch (localizacao.estado) {
      case EstadoLocalizacao.carregando:
        return localizacao.posicao == null
            ? 'Obtendo sua localização...'
            : 'Sua localização: ${localizacao.descricaoDoLocal}';
      case EstadoLocalizacao.disponivel:
        return 'Sua localização: ${localizacao.descricaoDoLocal}';
      case EstadoLocalizacao.bloqueada:
        return 'Permissão de localização bloqueada';
      case EstadoLocalizacao.servicoDesativado:
        return 'Localização do dispositivo desligada';
      case EstadoLocalizacao.erro:
        return 'Não foi possível obter sua localização';
      case EstadoLocalizacao.naoIniciado:
      case EstadoLocalizacao.semPermissao:
        return 'Permita a localização para ver eventos perto de você';
    }
  }

  Widget _acaoFaixa() {
    switch (localizacao.estado) {
      case EstadoLocalizacao.carregando:
        return const Padding(
          padding: EdgeInsets.all(12),
          child: SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2, color: kGreen),
          ),
        );
      case EstadoLocalizacao.disponivel:
        return IconButton(
          tooltip: 'Atualizar localização',
          onPressed: localizacao.solicitar,
          icon: const Icon(Icons.refresh, color: kGreen, size: 20),
        );
      case EstadoLocalizacao.bloqueada:
      case EstadoLocalizacao.servicoDesativado:
        return TextButton(
          onPressed: localizacao.abrirConfiguracoes,
          child: const Text('Configurações'),
        );
      case EstadoLocalizacao.erro:
        return TextButton(
          onPressed: localizacao.solicitar,
          child: const Text('Tentar de novo'),
        );
      case EstadoLocalizacao.naoIniciado:
      case EstadoLocalizacao.semPermissao:
        return TextButton(
          onPressed: localizacao.solicitar,
          child: const Text('Permitir'),
        );
    }
  }

  Widget _faixaLocalizacao() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.only(left: 12),
      decoration: BoxDecoration(
        color: kGreenLight,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.my_location, color: kGreen, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _textoFaixa(),
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
          ),
          _acaoFaixa(),
        ],
      ),
    );
  }

  void _abrirDetalhes(BuildContext context, Evento evento) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DetalhesEventoScreen(
          evento: evento,
          favoritos: favoritos,
        ),
      ),
    );
  }

  Widget _conteudo(BuildContext context, List<_Proximo> proximos) {
    if (eventos.carregando && eventos.eventos.isEmpty) {
      return const SizedBox(
        height: 160,
        child: Center(child: CircularProgressIndicator(color: kGreen)),
      );
    }
    if (proximos.isEmpty) {
      return EstadoVazio(
        icone: Icons.event_available_outlined,
        titulo: 'Nada planejado por perto',
        mensagem: 'Crie um evento para ele aparecer aqui.',
        acao: FilledButton.icon(
          onPressed: onCriar,
          icon: const Icon(Icons.add, size: 20),
          label: const Text('Criar evento'),
        ),
      );
    }
    return SizedBox(
      height: 196,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: proximos.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (_, i) {
          if (i == proximos.length) return _CartaoVerMais(aoTocar: onVerTodos);
          final item = proximos[i];
          return _CartaoProximo(
            evento: item.evento,
            km: item.km,
            aoAbrir: () => _abrirDetalhes(context, item.evento),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([localizacao, eventos]),
      builder: (context, _) {
        final proximos = _proximos();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              'Perto de você',
              subtitle: 'Eventos próximos à sua localização',
              trailing: GestureDetector(
                onTap: onVerTodos,
                child: const Text(
                  'Ver todos ›',
                  style: TextStyle(
                    color: kBlue,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
            _faixaLocalizacao(),
            const SizedBox(height: 12),
            _conteudo(context, proximos),
          ],
        );
      },
    );
  }
}

class _Proximo {
  const _Proximo(this.evento, this.km);

  final Evento evento;
  final double? km;
}

class _CartaoProximo extends StatelessWidget {
  const _CartaoProximo({
    required this.evento,
    required this.km,
    required this.aoAbrir,
  });

  final Evento evento;
  final double? km;
  final VoidCallback aoAbrir;

  @override
  Widget build(BuildContext context) {
    final distancia = km;
    return SizedBox(
      width: 230,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: cardBox(context, radius: 16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: aoAbrir,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: kGreenLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(evento.icone, color: kGreen, size: 22),
                      ),
                      const Spacer(),
                      if (distancia != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: kBlueLight,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.near_me, size: 12, color: kBlue),
                              const SizedBox(width: 4),
                              Text(
                                LocalizacaoService.formatarDistancia(distancia),
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: kBlue,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (evento.categoria.isNotEmpty) Tag(evento.categoria),
                  const SizedBox(height: 4),
                  Text(
                    evento.nome,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    evento.local,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: kMuted),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 12,
                        color: kMuted,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        evento.data,
                        style: const TextStyle(fontSize: 11, color: kMuted),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CartaoVerMais extends StatelessWidget {
  const _CartaoVerMais({required this.aoTocar});

  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            color: kGreenLight,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: kGreen.withValues(alpha: 0.4)),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: aoTocar,
            child: const Padding(
              padding: EdgeInsets.all(12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_circle_outline, color: kGreen, size: 36),
                  SizedBox(height: 8),
                  Text(
                    'Ver todos os eventos',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: kGreen,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
