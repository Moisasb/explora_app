import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../core/cores.dart';
import '../map_widgets.dart';
import '../models/evento.dart';
import '../services/favoritos_service.dart';
import '../services/localizacao_service.dart';
import '../theme.dart';
import 'detalhes_evento_screen.dart';

class MapaScreen extends StatefulWidget {
  const MapaScreen({
    super.key,
    required this.eventos,
    required this.favoritos,
    this.eventoInicial,
    this.localizacao,
  });

  final List<Evento> eventos;
  final FavoritosService favoritos;

  final Evento? eventoInicial;

  final LocalizacaoService? localizacao;

  @override
  State<MapaScreen> createState() => _MapaScreenState();
}

class _MapaScreenState extends State<MapaScreen> {
  final MapController _controlador = MapController();
  late final MapOptions _opcoes = _criarOpcoes();
  Evento? _selecionado;

  List<Evento> get _comLocalizacao =>
      widget.eventos.where((e) => e.temLocalizacao).toList();

  LatLng _ponto(Evento evento) => LatLng(evento.latitude!, evento.longitude!);

  @override
  void initState() {
    super.initState();
    final inicial = widget.eventoInicial;
    if (inicial != null && inicial.temLocalizacao) _selecionado = inicial;
    widget.localizacao?.addListener(_aoMudarLocalizacao);
  }

  @override
  void dispose() {
    widget.localizacao?.removeListener(_aoMudarLocalizacao);
    super.dispose();
  }

  void _aoMudarLocalizacao() {
    if (mounted) setState(() {});
  }

  Future<void> _irParaMinhaLocalizacao() async {
    final servico = widget.localizacao;
    if (servico == null) return;
    if (servico.posicao == null) await servico.solicitar();
    final posicao = servico.posicao;
    if (!mounted) return;
    if (posicao == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Não foi possível obter sua localização.'),
          ),
        );
      return;
    }
    _controlador.move(LatLng(posicao.latitude, posicao.longitude), 15);
  }

  MapOptions _criarOpcoes() {
    final inicial = widget.eventoInicial;
    if (inicial != null && inicial.temLocalizacao) {
      return MapOptions(initialCenter: _ponto(inicial), initialZoom: 15);
    }

    final pontos = _comLocalizacao.map(_ponto).toList();
    if (pontos.length > 1) {
      return MapOptions(
        initialCameraFit: CameraFit.coordinates(
          coordinates: pontos,
          padding: const EdgeInsets.all(72),
          maxZoom: 15,
        ),
      );
    }
    if (pontos.length == 1) {
      return MapOptions(initialCenter: pontos.first, initialZoom: 14);
    }
    return const MapOptions(
      initialCenter: LatLng(-14.235, -51.925),
      initialZoom: 4,
    );
  }

  void _zoom(double delta) {
    final camera = _controlador.camera;
    final novoZoom = (camera.zoom + delta).clamp(2.0, 19.0).toDouble();
    _controlador.move(camera.center, novoZoom);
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

  Widget _botaoMapa(IconData icone, String dica, VoidCallback aoPressionar) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      elevation: 3,
      borderRadius: BorderRadius.circular(10),
      child: IconButton(
        tooltip: dica,
        onPressed: aoPressionar,
        icon: Icon(icone),
      ),
    );
  }

  Widget _cartaoEvento(Evento evento) {
    final partes = [
      evento.categoria,
      evento.data,
      evento.horario,
    ].where((p) => p.isNotEmpty).join(' • ');

    return Card(
      elevation: 6,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    evento.nome,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Fechar',
                  onPressed: () => setState(() => _selecionado = null),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            if (partes.isNotEmpty) Text(partes),
            if (evento.local.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(evento.local),
            ],
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: kVerdeExplora),
                  onPressed: () => _abrirDetalhes(evento),
                  child: const Text('Ver detalhes'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selecionado = _selecionado;
    final semLocalizacao = _comLocalizacao.isEmpty;
    final usuario = widget.localizacao?.posicao;

    return Scaffold(
      appBar: AppBar(title: const Text('Mapa de eventos')),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _controlador,
            options: _opcoes,
            children: [
              const CamadaTiles(),
              MarkerLayer(
                markers: [
                  if (usuario != null)
                    Marker(
                      point: LatLng(usuario.latitude, usuario.longitude),
                      width: 26,
                      height: 26,
                      child: Container(
                        decoration: BoxDecoration(
                          color: kBlue,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: kBlue.withValues(alpha: 0.4),
                              blurRadius: 8,
                              spreadRadius: 4,
                            ),
                          ],
                        ),
                      ),
                    ),
                  for (final evento in _comLocalizacao)
                    Marker(
                      point: _ponto(evento),
                      width: 48,
                      height: 48,
                      alignment: Alignment.topCenter,
                      child: GestureDetector(
                        onTap: () => setState(() => _selecionado = evento),
                        child: Icon(
                          Icons.location_on,
                          size: 44,
                          color: evento.id == selecionado?.id
                              ? Colors.red
                              : kVerdeExplora,
                        ),
                      ),
                    ),
                ],
              ),
              const RichAttributionWidget(
                alignment: AttributionAlignment.bottomLeft,
                attributions: [
                  TextSourceAttribution('OpenStreetMap contributors'),
                ],
              ),
            ],
          ),
          Positioned(
            right: 12,
            top: 12,
            child: Column(
              children: [
                if (widget.localizacao != null) ...[
                  _botaoMapa(
                    Icons.my_location,
                    'Minha localização',
                    _irParaMinhaLocalizacao,
                  ),
                  const SizedBox(height: 8),
                ],
                _botaoMapa(Icons.add, 'Aproximar', () => _zoom(1)),
                const SizedBox(height: 8),
                _botaoMapa(Icons.remove, 'Afastar', () => _zoom(-1)),
              ],
            ),
          ),
          if (semLocalizacao)
            const Positioned(
              left: 12,
              right: 64,
              top: 12,
              child: Card(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('Nenhum evento com localização disponível.'),
                ),
              ),
            ),
          if (selecionado != null)
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: SafeArea(child: _cartaoEvento(selecionado)),
            ),
        ],
      ),
    );
  }
}
