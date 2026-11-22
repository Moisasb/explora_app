import 'package:flutter/material.dart';

import '../models/evento.dart';
import '../services/auth_service.dart';
import '../services/eventos_controller.dart';
import '../services/favoritos_service.dart';
import '../services/localizacao_service.dart';
import '../theme.dart';
import '../widgets.dart';
import 'acoes_evento.dart';
import 'detalhes_evento_screen.dart';
import 'mapa_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.auth,
    required this.favoritos,
    required this.eventos,
    required this.localizacao,
  });

  final AuthService auth;
  final FavoritosService favoritos;
  final EventosController eventos;
  final LocalizacaoService localizacao;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const List<List<Color>> _degrades = [
    [kGreen, Color(0xFF2E8B57)],
    [kBlue, Color(0xFF4A8BE0)],
    [Color(0xFF7B5EA7), Color(0xFFE08A4A)],
  ];

  final TextEditingController _pesquisa = TextEditingController();
  String _categoria = 'Todas';
  bool _somenteFavoritos = false;

  @override
  void dispose() {
    _pesquisa.dispose();
    super.dispose();
  }

  List<String> _categorias() {
    final vistas = <String>{};
    for (final evento in widget.eventos.eventos) {
      if (evento.categoria.isNotEmpty) vistas.add(evento.categoria);
    }
    return ['Todas', ...vistas];
  }

  List<Evento> _filtrar(String categoria) {
    final busca = _pesquisa.text.toLowerCase().trim();
    return widget.eventos.eventos.where((evento) {
      final okBusca = busca.isEmpty ||
          evento.nome.toLowerCase().contains(busca) ||
          evento.local.toLowerCase().contains(busca) ||
          evento.categoria.toLowerCase().contains(busca);
      final okCategoria = categoria == 'Todas' || evento.categoria == categoria;
      final okFavorito = !_somenteFavoritos || widget.favoritos.contem(evento.id);
      return okBusca && okCategoria && okFavorito;
    }).toList();
  }

  void _mensagem(String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _alternarFavorito(Evento evento) async {
    final adicionado = await widget.favoritos.alternar(evento.id);
    if (!mounted) return;
    _mensagem(
      adicionado
          ? 'Evento adicionado aos favoritos.'
          : 'Evento removido dos favoritos.',
    );
  }

  void _alternarFiltroFavoritos() {
    setState(() => _somenteFavoritos = !_somenteFavoritos);
    if (_somenteFavoritos && widget.favoritos.total == 0) {
      _mensagem('Você ainda não salvou nenhum favorito.');
    }
  }

  void _abrirDetalhes(Evento evento) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DetalhesEventoScreen(
          evento: evento,
          favoritos: widget.favoritos,
        ),
      ),
    );
  }

  void _abrirMapa() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MapaScreen(
          eventos: widget.eventos.eventos,
          favoritos: widget.favoritos,
          localizacao: widget.localizacao,
        ),
      ),
    );
  }

  Widget _cabecalho() {
    return AppHeader(
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Novo evento',
            onPressed: () => abrirNovoEvento(context),
            icon: const Icon(Icons.add_circle_outline, color: kGreen),
          ),
          IconButton(
            tooltip: 'Mapa de eventos',
            onPressed: _abrirMapa,
            icon: const Icon(Icons.map_outlined, color: kGreen),
          ),
          IconButton(
            tooltip: _somenteFavoritos ? 'Mostrar todos' : 'Só favoritos',
            onPressed: _alternarFiltroFavoritos,
            icon: Icon(
              _somenteFavoritos ? Icons.favorite : Icons.favorite_border,
              color: _somenteFavoritos ? Colors.redAccent : kGreen,
            ),
          ),
        ],
      ),
    );
  }

  Widget _saudacao() {
    final usuario = widget.auth.usuario;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            usuario == null
                ? 'Encontre seu próximo evento'
                : 'Olá, ${usuario.primeiroNome}!',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            usuario == null
                ? 'Shows, festivais e experiências perto de você.'
                : 'Veja o que está acontecendo por aí.',
            style: const TextStyle(fontSize: 13, color: kMuted),
          ),
        ],
      ),
    );
  }

  Widget _campoBusca() {
    OutlineInputBorder borda([Color cor = kBorder]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: cor),
        );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        controller: _pesquisa,
        onChanged: (_) => setState(() {}),
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Buscar eventos, locais...',
          hintStyle: const TextStyle(fontSize: 13, color: kMuted),
          prefixIcon: const Icon(Icons.search, color: kMuted),
          suffixIcon: _pesquisa.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Limpar',
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () => setState(_pesquisa.clear),
                ),
          filled: true,
          fillColor: context.superficie,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          border: borda(),
          enabledBorder: borda(),
          focusedBorder: borda(kGreen),
        ),
      ),
    );
  }

  Widget _chips(List<String> categorias, String selecionada) {
    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          for (final categoria in categorias)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => setState(() => _categoria = categoria),
                child: Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: categoria == selecionada ? kGreen : context.superficie,
                    borderRadius: BorderRadius.circular(20),
                    border: categoria == selecionada
                        ? null
                        : Border.all(color: kBorder),
                  ),
                  child: Text(
                    categoria,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: categoria == selecionada ? Colors.white : null,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _avisoDemonstracao() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
      decoration: BoxDecoration(
        color: kBlueLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.cloud_off_outlined, color: kBlue, size: 20),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Servidor indisponível. Exibindo eventos de demonstração.',
              style: TextStyle(fontSize: 12.5),
            ),
          ),
          TextButton(
            onPressed: widget.eventos.carregar,
            child: const Text('Tentar novamente'),
          ),
        ],
      ),
    );
  }

  Widget _destaques(List<Evento> destaques) {
    return SizedBox(
      height: 150,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: destaques.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (_, i) => _CartaoDestaque(
          evento: destaques[i],
          cores: _degrades[i % _degrades.length],
          aoAbrir: () => _abrirDetalhes(destaques[i]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.favoritos,
        widget.auth,
        widget.eventos,
      ]),
      builder: (context, _) {
        final controlador = widget.eventos;
        final categorias = _categorias();
        final categoria = categorias.contains(_categoria) ? _categoria : 'Todas';
        final lista = _filtrar(categoria);
        final busca = _pesquisa.text.trim();
        final filtrando = busca.isNotEmpty || categoria != 'Todas' || _somenteFavoritos;
        final destaques = controlador.eventos.where((e) => e.destaque).toList();
        final primeiraCarga = controlador.carregando && controlador.eventos.isEmpty;

        final String titulo;
        if (_somenteFavoritos) {
          titulo = 'Meus favoritos';
        } else if (filtrando) {
          titulo = 'Resultados';
        } else {
          titulo = 'Próximos eventos';
        }

        return RefreshIndicator(
          color: kGreen,
          onRefresh: controlador.carregar,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              _cabecalho(),
              _saudacao(),
              _campoBusca(),
              const SizedBox(height: 12),
              if (categorias.length > 1) _chips(categorias, categoria),
              if (controlador.demonstrativo && !primeiraCarga) _avisoDemonstracao(),
              if (primeiraCarga)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 60),
                  child: Center(child: CircularProgressIndicator(color: kGreen)),
                )
              else ...[
                if (!filtrando && destaques.isNotEmpty) ...[
                  const SectionHeader('Em destaque'),
                  _destaques(destaques),
                ],
                SectionHeader(
                  titulo,
                  subtitle: '${lista.length} '
                      '${lista.length == 1 ? 'evento' : 'eventos'}',
                ),
                if (lista.isEmpty && controlador.eventos.isEmpty)
                  EstadoVazio(
                    icone: Icons.event_available_outlined,
                    titulo: 'Nada planejado por aqui',
                    mensagem:
                        'Você ainda não tem eventos. Crie o primeiro e acompanhe tudo em um só lugar.',
                    acao: FilledButton.icon(
                      onPressed: () => abrirNovoEvento(context),
                      icon: const Icon(Icons.add, size: 20),
                      label: const Text('Criar evento'),
                    ),
                  )
                else if (lista.isEmpty)
                  EstadoVazio(
                    icone: _somenteFavoritos
                        ? Icons.favorite_border
                        : Icons.search_off,
                    titulo: _somenteFavoritos
                        ? 'Nenhum favorito por aqui'
                        : 'Nenhum evento encontrado',
                    mensagem: _somenteFavoritos
                        ? 'Toque no coração de um evento para salvá-lo.'
                        : 'Tente outra busca ou outra categoria.',
                  )
                else
                  for (final evento in lista)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      child: _CartaoEvento(
                        evento: evento,
                        favorito: widget.favoritos.contem(evento.id),
                        aoAbrir: () => _abrirDetalhes(evento),
                        aoFavoritar: () => _alternarFavorito(evento),
                        aoEditar: () => abrirEdicaoEvento(context, evento),
                        aoExcluir: () => excluirEvento(context, evento),
                      ),
                    ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _CartaoDestaque extends StatelessWidget {
  const _CartaoDestaque({
    required this.evento,
    required this.cores,
    required this.aoAbrir,
  });

  final Evento evento;
  final List<Color> cores;
  final VoidCallback aoAbrir;

  @override
  Widget build(BuildContext context) {
    final detalhe = [evento.data, evento.local].where((t) => t.isNotEmpty).join(' • ');

    return GestureDetector(
      onTap: aoAbrir,
      child: Container(
        width: 250,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(
            colors: cores,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: 0,
              top: 0,
              child: Icon(evento.icone, size: 44, color: Colors.white38),
            ),
            Align(
              alignment: Alignment.bottomLeft,
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (evento.categoria.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      evento.categoria.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                Text(
                  evento.nome,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  detalhe,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70, fontSize: 11.5),
                ),
              ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartaoEvento extends StatelessWidget {
  const _CartaoEvento({
    required this.evento,
    required this.favorito,
    required this.aoAbrir,
    required this.aoFavoritar,
    required this.aoEditar,
    required this.aoExcluir,
  });

  final Evento evento;
  final bool favorito;
  final VoidCallback aoAbrir;
  final VoidCallback aoFavoritar;
  final VoidCallback aoEditar;
  final VoidCallback aoExcluir;

  @override
  Widget build(BuildContext context) {
    final quando = [evento.data, evento.horario].where((t) => t.isNotEmpty).join(' • ');

    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: cardBox(context, radius: 16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: aoAbrir,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    color: kGreenLight,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(evento.icone, color: kGreen, size: 30),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (evento.categoria.isNotEmpty) Tag(evento.categoria),
                      const SizedBox(height: 4),
                      Text(
                        evento.nome,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (evento.local.isNotEmpty)
                        Row(
                          children: [
                            const Icon(Icons.location_on_outlined, size: 13, color: kMuted),
                            const SizedBox(width: 3),
                            Expanded(
                              child: Text(
                                evento.local,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12, color: kMuted),
                              ),
                            ),
                          ],
                        ),
                      if (quando.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today_outlined, size: 12, color: kMuted),
                              const SizedBox(width: 4),
                              Text(
                                quando,
                                style: const TextStyle(fontSize: 12, color: kMuted),
                              ),
                            ],
                          ),
                        ),
                      if (evento.preco.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            evento.preco,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: kGreen,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: favorito ? 'Remover dos favoritos' : 'Adicionar aos favoritos',
                      onPressed: aoFavoritar,
                      icon: Icon(
                        favorito ? Icons.favorite : Icons.favorite_border,
                        color: favorito ? Colors.redAccent : kMuted,
                      ),
                    ),
                    PopupMenuButton<String>(
                      tooltip: 'Mais opções',
                      padding: EdgeInsets.zero,
                      icon: const Icon(Icons.more_vert, color: kMuted),
                      onSelected: (acao) {
                        if (acao == 'editar') {
                          aoEditar();
                        } else {
                          aoExcluir();
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem<String>(
                          value: 'editar',
                          child: ListTile(
                            leading: Icon(Icons.edit_outlined),
                            title: Text('Editar'),
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                        PopupMenuItem<String>(
                          value: 'excluir',
                          child: ListTile(
                            leading: Icon(Icons.delete_outline, color: Colors.redAccent),
                            title: Text('Excluir'),
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
