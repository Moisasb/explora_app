import 'package:flutter/material.dart';

import '../core/cores.dart';
import '../core/servicos.dart';
import '../models/evento.dart';
import '../services/favoritos_service.dart';
import 'acoes_evento.dart';
import 'mapa_screen.dart';

class DetalhesEventoScreen extends StatelessWidget {
  const DetalhesEventoScreen({
    super.key,
    required this.evento,
    required this.favoritos,
  });

  final Evento evento;
  final FavoritosService favoritos;

  Future<void> _alternarFavorito(BuildContext context) async {
    final mensagens = ScaffoldMessenger.of(context);
    final adicionado = await favoritos.alternar(evento.id);
    mensagens
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            adicionado
                ? 'Evento adicionado aos favoritos.'
                : 'Evento removido dos favoritos.',
          ),
        ),
      );
  }

  Future<void> _excluir(BuildContext context, Evento evento) async {
    final navegador = Navigator.of(context);
    final excluido = await excluirEvento(context, evento);
    if (excluido) navegador.pop();
  }

  void _abrirMapa(BuildContext context, Evento evento) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MapaScreen(
          eventos: [evento],
          eventoInicial: evento,
          favoritos: favoritos,
        ),
      ),
    );
  }

  Widget _linhaInformacao(
    BuildContext context,
    IconData icone,
    String rotulo,
    String valor,
  ) {
    if (valor.isEmpty) return const SizedBox.shrink();
    final esquema = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: kVerdeExplora.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icone, color: kVerdeExplora, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rotulo,
                  style: TextStyle(
                    fontSize: 12,
                    color: esquema.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  valor,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controlador = ServicosApp.of(context).eventos;
    return ListenableBuilder(
      listenable: controlador,
      builder: (context, _) =>
          _conteudo(context, controlador.porId(evento.id) ?? evento),
    );
  }

  Widget _conteudo(BuildContext context, Evento evento) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 200,
            backgroundColor: kVerdeExplora,
            foregroundColor: Colors.white,
            title: const Text('Detalhes do evento'),
            actions: [
              IconButton(
                tooltip: 'Editar evento',
                onPressed: () => abrirEdicaoEvento(context, evento),
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: 'Excluir evento',
                onPressed: () => _excluir(context, evento),
                icon: const Icon(Icons.delete_outline),
              ),
              ListenableBuilder(
                listenable: favoritos,
                builder: (context, _) {
                  final favorito = favoritos.contem(evento.id);
                  return IconButton(
                    tooltip: favorito
                        ? 'Remover dos favoritos'
                        : 'Adicionar aos favoritos',
                    onPressed: () => _alternarFavorito(context),
                    icon: Icon(
                      favorito ? Icons.favorite : Icons.favorite_border,
                      color: favorito ? Colors.redAccent : Colors.white,
                    ),
                  );
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF005C43), kVerdeExplora],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 40),
                    child: Icon(evento.icone, size: 84, color: Colors.white70),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (evento.categoria.isNotEmpty)
                      Chip(
                        avatar: Icon(evento.icone, size: 18, color: kVerdeExplora),
                        label: Text(evento.categoria),
                      ),
                    const SizedBox(height: 8),
                    Text(
                      evento.nome,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _linhaInformacao(
                      context,
                      Icons.calendar_today_outlined,
                      'Data',
                      evento.data,
                    ),
                    _linhaInformacao(
                      context,
                      Icons.access_time,
                      'Horário',
                      evento.horario,
                    ),
                    _linhaInformacao(
                      context,
                      Icons.location_on_outlined,
                      'Local',
                      evento.local,
                    ),
                    _linhaInformacao(
                      context,
                      Icons.confirmation_number_outlined,
                      'Ingresso',
                      evento.preco,
                    ),
                    const Divider(height: 32),
                    const Text(
                      'Sobre o evento',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      evento.descricao.isEmpty
                          ? 'Este evento ainda não possui descrição.'
                          : evento.descricao,
                      style: const TextStyle(fontSize: 15, height: 1.5),
                    ),
                    const SizedBox(height: 24),
                    if (evento.temLocalizacao)
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: kVerdeExplora,
                            minimumSize: const Size(0, 48),
                          ),
                          onPressed: () => _abrirMapa(context, evento),
                          icon: const Icon(Icons.map_outlined),
                          label: const Text('Ver no mapa'),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
