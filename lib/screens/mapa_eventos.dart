import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../map_widgets.dart';
import '../theme.dart';
import '../widgets.dart';

const List<BoxShadow> _sombraControle = [
  BoxShadow(color: Colors.black38, blurRadius: 10, offset: Offset(0, 3)),
];

class Evento {
  final String titulo, categoria, horario, distancia, preco, label;
  final LatLng ponto;
  final IconData icone;
  final Color cor;
  final String? foto;
  const Evento(this.titulo, this.categoria, this.horario, this.distancia, this.preco, this.label, this.ponto, this.icone, this.cor, {this.foto});
}

const _eventos = <Evento>[
  Evento('Festival de Música no Ibirapuera', 'Música', '14:00 - 22:00', '1.2 km de você', 'R\$ 60', 'R\$ 60',
      LatLng(-23.5874, -46.6576), Icons.music_note, kGreen, foto: 'assets/images/festival_ibirapuera.jpg'),
  Evento('Feira Gastronômica da Vila Mariana', 'Gastronomia', '11:00 - 20:00', '2.4 km de você', 'Grátis', 'Grátis',
      LatLng(-23.5890, -46.6350), Icons.restaurant, kBlue),
  Evento('Jazz no Parque', 'Música', '18:00 - 21:00', '3.1 km de você', 'R\$ 45', 'R\$ 45',
      LatLng(-23.5770, -46.6700), Icons.confirmation_number_outlined, kGreen),
  Evento('Corrida de Rua Moema', 'Esportes', '07:00 - 10:00', '1.8 km de você', 'Grátis', 'Grátis',
      LatLng(-23.6010, -46.6650), Icons.directions_run, kBlue),
];

const _centro = LatLng(-23.5874, -46.6576);

class MapaEventosScreen extends StatefulWidget {
  const MapaEventosScreen({super.key});
  @override
  State<MapaEventosScreen> createState() => _MapaEventosScreenState();
}

class _MapaEventosScreenState extends State<MapaEventosScreen> {
  final _map = MapController();
  String _filtro = 'Hoje';
  Evento _sel = _eventos.first;

  List<Evento> get _visiveis => _filtro == 'Hoje' ? _eventos : _eventos.where((e) => e.categoria == _filtro).toList();

  void _zoom(double delta) => _map.move(_map.camera.center, (_map.camera.zoom + delta).clamp(3, 19));

  @override
  Widget build(BuildContext context) {
    final visiveis = _visiveis;
    final sel = visiveis.contains(_sel) ? _sel : (visiveis.isNotEmpty ? visiveis.first : null);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: estiloBarraStatus(context),
      child: Scaffold(
      body: Stack(children: [
        Positioned.fill(
          child: FlutterMap(
            mapController: _map,
            options: const MapOptions(initialCenter: _centro, initialZoom: 14),
            children: [
              const CamadaTiles(),
              MarkerLayer(markers: [
                for (final e in visiveis)
                  Marker(
                    point: e.ponto, width: 64, height: 62, alignment: Alignment.topCenter,
                    child: GestureDetector(onTap: () => setState(() => _sel = e), child: _Pin(e, selecionado: e == sel)),
                  ),
              ]),
              const RichAttributionWidget(
                alignment: AttributionAlignment.bottomLeft,
                attributions: [TextSourceAttribution('© OpenStreetMap contributors')],
              ),
            ],
          ),
        ),
        SafeArea(
          child: Column(children: [
            AppHeader(onBack: () => Navigator.pop(context)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: DecoratedBox(
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), boxShadow: _sombraControle),
                child: TextField(
                decoration: InputDecoration(
                  hintText: 'Buscar eventos próximos no mapa...',
                  hintStyle: const TextStyle(fontSize: 13, color: kMuted),
                  prefixIcon: const Icon(Icons.search, color: kMuted),
                  filled: true, fillColor: context.superficie,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: const BorderSide(color: kBorder)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: const BorderSide(color: kBorder)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: const BorderSide(color: kBlue)),
                ),
              ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 34,
              child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16), children: [
                _filtroChip('Hoje', Icons.calendar_today),
                _filtroChip('Música', Icons.music_note),
                _filtroChip('Gastronomia', Icons.restaurant),
                _filtroChip('Esportes', Icons.directions_run),
              ]),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 16, top: 12),
                child: Column(children: [
                  Container(
                    decoration: BoxDecoration(color: context.superficie, shape: BoxShape.circle, border: Border.all(color: kBorder), boxShadow: _sombraControle),
                    child: IconButton(onPressed: () => _map.move(_centro, 14), icon: const Icon(Icons.my_location, color: kBlue)),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(color: context.superficie, borderRadius: BorderRadius.circular(24), border: Border.all(color: kBorder), boxShadow: _sombraControle),
                    child: Column(children: [
                      IconButton(onPressed: () => _zoom(1), icon: const Icon(Icons.add)),
                      const SizedBox(width: 30, child: Divider(height: 1)),
                      IconButton(onPressed: () => _zoom(-1), icon: const Icon(Icons.remove)),
                    ]),
                  ),
                ]),
              ),
            ),
            const Spacer(),
            if (sel != null) _eventoCard(sel),
            const SizedBox(height: 16),
          ]),
        ),
      ]),
    ));
  }

  Widget _filtroChip(String label, IconData icon) {
    final on = _filtro == label;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () => setState(() => _filtro = label),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(color: on ? kBlue : context.superficie, borderRadius: BorderRadius.circular(20), border: on ? null : Border.all(color: kBorder)),
          child: Row(children: [
            Icon(icon, size: 14, color: on ? Colors.white : null), const SizedBox(width: 6),
            Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: on ? Colors.white : null)),
          ]),
        ),
      ),
    );
  }

  Widget _eventoCard(Evento e) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: context.superficie, borderRadius: BorderRadius.circular(18), boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 14, offset: Offset(0, 4))]),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Stack(children: [
              PhotoBox(height: 84, width: 84, colors: const [Color(0xFF7B3FA0), Color(0xFFE0703A)], icon: e.icone, asset: e.foto),
              const Positioned(left: 6, top: 6, child: Tag('HOJE', color: kBlue, solid: true)),
            ]),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text(e.categoria == 'Música' ? 'MÚSICA AO VIVO' : e.categoria.toUpperCase(), style: const TextStyle(color: kGreen, fontSize: 9.5, fontWeight: FontWeight.w800)),
                  const Spacer(),
                  const Icon(Icons.near_me, size: 11, color: kBlue), const SizedBox(width: 3),
                  Text(e.distancia, style: const TextStyle(fontSize: 10, color: kBlue, fontWeight: FontWeight.w600)),
                ]),
                const SizedBox(height: 3),
                Text(e.titulo, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, height: 1.2)),
                const SizedBox(height: 4),
                Row(children: [
                  const Icon(Icons.access_time, size: 12, color: kMuted), const SizedBox(width: 4),
                  Text(e.horario, style: const TextStyle(fontSize: 10.5, color: kMuted)),
                ]),
                const SizedBox(height: 4),
                Row(children: [
                  const Expanded(child: Text('Ingressos a partir de', style: TextStyle(fontSize: 10, color: kMuted))),
                  Text(e.preco, style: const TextStyle(color: kGreen, fontWeight: FontWeight.w800, fontSize: 16)),
                ]),
              ]),
            ),
          ]),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 40)),
              onPressed: () => _map.move(e.ponto, 16),
              icon: const Icon(Icons.navigation_outlined, size: 16),
              label: const Text('Como Chegar'),
            ),
          ),
        ]),
      );
}

class _Pin extends StatelessWidget {
  final Evento e;
  final bool selecionado;
  const _Pin(this.e, {required this.selecionado});
  @override
  Widget build(BuildContext context) => Column(children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          decoration: BoxDecoration(color: context.superficie, borderRadius: BorderRadius.circular(8), border: Border.all(color: selecionado ? e.cor : kBorder, width: selecionado ? 1.5 : 1)),
          child: Text(e.label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: e.cor)),
        ),
        const SizedBox(height: 3),
        Container(
          width: selecionado ? 36 : 30, height: selecionado ? 36 : 30,
          decoration: BoxDecoration(color: e.cor, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2), boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)]),
          child: Icon(e.icone, size: 16, color: Colors.white),
        ),
      ]);
}
