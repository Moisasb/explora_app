import 'package:flutter/material.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import '../map_widgets.dart';
import 'mapa_eventos.dart';
import 'planejar_roteiro.dart';

class RoteiroScreen extends StatefulWidget {
  final VoidCallback onBack;
  const RoteiroScreen({super.key, required this.onBack});
  @override
  State<RoteiroScreen> createState() => _RoteiroScreenState();
}

class _RoteiroScreenState extends State<RoteiroScreen> {
  bool get _iniciado => roteiroIniciado.value;
  bool _favorito = false;

  @override
  void initState() {
    super.initState();
    roteiroIniciado.addListener(_rebuild);
  }

  void _rebuild() => setState(() {});

  @override
  void dispose() {
    roteiroIniciado.removeListener(_rebuild);
    super.dispose();
  }

  void _editar() => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PlanejarRoteiroScreen(editar: plano.value)));

  void _planejar() => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PlanejarRoteiroScreen()));

  Widget _semRoteiro() {
    return Column(children: [
      AppHeader(onBack: widget.onBack),
      Expanded(
        child: Center(
          child: SingleChildScrollView(
            child: EstadoVazio(
              icone: Icons.route_outlined,
              titulo: 'Nada planejado',
              mensagem: 'Você ainda não tem roteiros. Crie um para ver o dia a dia aqui.',
              acao: FilledButton.icon(
                onPressed: _planejar,
                icon: const Icon(Icons.add_location_alt_outlined, size: 18),
                label: const Text('Criar roteiro'),
              ),
            ),
          ),
        ),
      ),
    ]);
  }

  void _abrirMapa() => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MapaEventosScreen()));

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Plano?>(
      valueListenable: plano,
      builder: (_, p, _) {
        if (p == null) return _semRoteiro();
        final lista = _iniciado ? atividades : atividades.where((a) => a.status != Status.concluido).toList();
        final feitas = _iniciado ? 2 : 0;
        return Column(children: [
          AppHeader(
            onBack: widget.onBack,
            trailing: GestureDetector(
              onTap: () => setState(() => _favorito = !_favorito),
              child: Container(
                width: 40, height: 40,
                decoration: BoxDecoration(color: context.superficie, shape: BoxShape.circle, border: Border.all(color: kBorder)),
                child: Icon(_favorito ? Icons.favorite : Icons.favorite_border, size: 20, color: _favorito ? Colors.redAccent : kGreen),
              ),
            ),
          ),
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 16), children: [
              _resumo(p, feitas),
              const SizedBox(height: 18),
              Row(children: [
                const Text('Dias de Viagem', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                const Spacer(),
                Text(_iniciado ? 'Dia 3 em execução' : 'Roteiro inicia em ${dmy(p.inicio)}', style: const TextStyle(fontSize: 10.5, color: kMuted)),
              ]),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(color: kGreen, borderRadius: BorderRadius.circular(20)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.calendar_today, size: 13, color: Colors.white),
                    const SizedBox(width: 6),
                    Text('Dia 1 • ${p.inicio.day} ${['Jan','Fev','Mar','Abr','Mai','Jun','Jul','Ago','Set','Out','Nov','Dez'][p.inicio.month - 1]} (Hoje)',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
                  ]),
                ),
              ),
              const SizedBox(height: 18),
              Row(children: [
                const Icon(Icons.event_note, color: kGreen, size: 18),
                const SizedBox(width: 6),
                const Text('Roteiro Diário', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                const Spacer(),
                const Text('Sexta-feira, 03/06/2024', style: TextStyle(fontSize: 10.5, color: kMuted)),
              ]),
              const SizedBox(height: 14),
              for (var i = 0; i < lista.length; i++) _TimelineRow(lista[i], last: i == lista.length - 1),
              const SizedBox(height: 14),
              _mapaDoDia(),
            ]),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            decoration: BoxDecoration(color: context.superficie, border: const Border(top: BorderSide(color: kBorder))),
            child: _iniciado
                ? Row(children: [
                    Expanded(child: OutlinedButton.icon(onPressed: _editar, icon: const Icon(Icons.edit_note, size: 20), label: const Text('Editar Roteiro'))),
                    const SizedBox(width: 10),
                    Expanded(child: FilledButton.icon(onPressed: _abrirMapa, icon: const Icon(Icons.directions_run, size: 18), label: const Text('Próxima Parada'))),
                  ])
                : SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(onPressed: _editar, icon: const Icon(Icons.edit_note, size: 20), label: const Text('Editar Roteiro')),
                  ),
          ),
        ]);
      },
    );
  }

  Widget _resumo(Plano p, int feitas) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: kBorder),
          gradient: LinearGradient(colors: [kGreenLight, context.superficie], begin: Alignment.topCenter, end: Alignment.bottomCenter),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.location_on, color: kGreen, size: 20),
            const SizedBox(width: 4),
            Expanded(child: Text(p.destino, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800))),
            if (_iniciado) const Tag('EM ANDAMENTO', icon: Icons.circle),
          ]),
          Padding(
            padding: const EdgeInsets.only(left: 24, top: 2),
            child: Text('${intervalo(p).replaceFirst(' de ', ' à ')} • ${p.dias} dias', style: const TextStyle(fontSize: 10.5, color: kMuted)),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: context.superficie, borderRadius: BorderRadius.circular(12), border: Border.all(color: kBorder)),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('ORÇAMENTO PREVISTO', style: TextStyle(fontSize: 8.5, color: kMuted, fontWeight: FontWeight.w700)),
                  Text(moeda(p.orcamento, cents: true), style: const TextStyle(color: kBlue, fontWeight: FontWeight.w800, fontSize: 15)),
                ]),
              ),
              if (_iniciado)
                const Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text('GASTO REALIZADO', style: TextStyle(fontSize: 8.5, color: kMuted, fontWeight: FontWeight.w700)),
                    Text('R\$ 840,00', style: TextStyle(color: kBlue, fontWeight: FontWeight.w800, fontSize: 15)),
                  ]),
                ),
            ]),
          ),
          const SizedBox(height: 12),
          Row(children: [
            const Text('Progresso do Roteiro', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
            const Spacer(),
            Text('$feitas de 6 Concluídas (${(feitas / 6 * 100).round()}%)', style: const TextStyle(fontSize: 10.5, color: kGreen, fontWeight: FontWeight.w800)),
          ]),
          const SizedBox(height: 6),
          ProgressBar(feitas / 6),
          const SizedBox(height: 12),
          _iniciado
              ? Row(children: [
                  Expanded(child: OutlinedButton.icon(onPressed: _abrirMapa, icon: const Icon(Icons.map_outlined, size: 18), label: const Text('Mapa da Rota'))),
                  const SizedBox(width: 10),
                  Expanded(child: FilledButton.icon(onPressed: () => mostrarEmBreve(context), icon: const Icon(Icons.add, size: 18), label: const Text('Nova Atividade'))),
                ])
              : OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(minimumSize: const Size(0, 42)),
                  onPressed: () => roteiroIniciado.value = true,
                  icon: const Icon(Icons.flight_takeoff, size: 18),
                  label: const Text('Iniciar Roteiro'),
                ),
        ]),
      );

  Widget _mapaDoDia() => Container(
        padding: const EdgeInsets.all(12),
        decoration: cardBox(context, radius: 16),
        child: Column(children: [
          Row(children: [
            const Icon(Icons.route, color: kGreen, size: 18),
            const SizedBox(width: 6),
            const Text('Mapa do Dia', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
            const Spacer(),
            GestureDetector(
              onTap: _abrirMapa,
              child: const Row(children: [
                Text('Expandir Mapa', style: TextStyle(color: kBlue, fontWeight: FontWeight.w800, fontSize: 11)),
                SizedBox(width: 4),
                Icon(Icons.open_in_new, size: 13, color: kBlue),
              ]),
            ),
          ]),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: 150, width: double.infinity,
              child: Stack(children: [
                const Positioned.fill(child: RotaMapaPreview()),
                Positioned(
                  left: 8, bottom: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(8)),
                    child: const Row(children: [
                      Icon(Icons.location_on, size: 11, color: Colors.white), SizedBox(width: 3),
                      Text('4 Paradas cadastradas hoje', style: TextStyle(color: Colors.white, fontSize: 9)),
                    ]),
                  ),
                ),
                Positioned(
                  right: 8, bottom: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: kBlue, borderRadius: BorderRadius.circular(8)),
                    child: const Text('18.5 km total', style: TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w800)),
                  ),
                ),
              ]),
            ),
          ),
        ]),
      );
}

class _TimelineRow extends StatelessWidget {
  final Atividade a;
  final bool last;
  const _TimelineRow(this.a, {required this.last});

  Widget _dot(BuildContext context) {
    switch (a.status) {
      case Status.concluido:
        return Container(width: 22, height: 22, decoration: const BoxDecoration(color: kGreen, shape: BoxShape.circle), child: const Icon(Icons.check, size: 14, color: Colors.white));
      case Status.agora:
        return Container(
          width: 22, height: 22,
          decoration: BoxDecoration(color: kBlue, shape: BoxShape.circle, border: Border.all(color: context.superficie, width: 4), boxShadow: [BoxShadow(color: kBlue.withValues(alpha: .5), spreadRadius: 2)]),
        );
      case Status.programado:
        return Container(width: 14, height: 14, margin: const EdgeInsets.all(4), decoration: BoxDecoration(color: const Color(0xFF8A94B8), shape: BoxShape.circle, border: Border.all(color: context.superficie, width: 2)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(
          width: 30,
          child: Column(children: [
            const SizedBox(height: 16),
            _dot(context),
            if (!last) Expanded(child: Container(width: 2, color: kBorder)),
          ]),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Column(children: [
              _card(context),
              if (a.nota != null) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(color: kBlueLight, borderRadius: BorderRadius.circular(10)),
                  child: Row(children: [
                    Icon(a.notaIcone, size: 14, color: kGreen), const SizedBox(width: 8),
                    Expanded(child: Text(a.nota!, style: const TextStyle(fontSize: 10.5, color: kMuted))),
                  ]),
                ),
              ],
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _card(BuildContext context) {
    final agora = a.status == Status.agora;
    final concluido = a.status == Status.concluido;
    final tag = concluido
        ? const Tag('Concluído', icon: Icons.check_circle_outline)
        : agora
            ? const Tag('AGORA', solid: true, icon: Icons.play_circle_outline)
            : const Tag('Programado', color: kBlue, bg: kBlueLight);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: cardBox(context, border: agora ? kGreen : kBorder, bw: agora ? 1.5 : 1),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          Text(a.hora, style: TextStyle(fontSize: agora ? 20 : 15, fontWeight: FontWeight.w800, color: kBlue)),
          const SizedBox(width: 6),
          Text(a.duracao, style: const TextStyle(fontSize: 10.5, color: kMuted)),
          const Spacer(),
          tag,
        ]),
        const SizedBox(height: 6),
        Text(a.titulo, style: TextStyle(fontSize: agora ? 18 : 14.5, fontWeight: FontWeight.w800, height: 1.2)),
        const SizedBox(height: 6),
        Text(a.descricao, style: const TextStyle(fontSize: 11, color: kMuted, height: 1.35)),
        if (agora) ...[
          const SizedBox(height: 10),
          PhotoBox(
            height: 130, width: double.infinity, asset: a.foto,
            colors: const [Color(0xFF6FB6E8), Color(0xFF2E8B57)], icon: Icons.airline_seat_recline_extra,
            child: Stack(children: [
              Positioned(
                left: 8, bottom: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(6)),
                  child: Text(a.legendaFoto ?? '', style: const TextStyle(color: Colors.white, fontSize: 9.5)),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 10),
          Row(children: [
            const Icon(Icons.local_activity_outlined, size: 14, color: kGreen), const SizedBox(width: 4),
            Text(a.custo, style: const TextStyle(color: kGreen, fontWeight: FontWeight.w800, fontSize: 12)),
            const Spacer(),
            const Icon(Icons.near_me_outlined, size: 13, color: kMuted), const SizedBox(width: 4),
            Text(a.direita, style: const TextStyle(fontSize: 10.5, color: kMuted)),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: FilledButton.icon(style: FilledButton.styleFrom(minimumSize: const Size(0, 40)), onPressed: () => mostrarEmBreve(context), icon: const Icon(Icons.navigation_outlined, size: 16), label: const Text('Como Chegar'))),
            const SizedBox(width: 8),
            Expanded(child: OutlinedButton.icon(style: OutlinedButton.styleFrom(minimumSize: const Size(0, 40)), onPressed: () => mostrarEmBreve(context), icon: const Icon(Icons.qr_code_2, size: 16), label: const Text('Ver Ingresso'))),
          ]),
        ] else ...[
          const Divider(height: 18),
          Row(children: [
            Text(a.custo, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: a.custo == 'Gratuito' ? kGreen : kBlue)),
            const Spacer(),
            if (concluido) const Icon(Icons.check_circle_outline, size: 13, color: kMuted),
            if (concluido) const SizedBox(width: 4),
            Text(a.direita, style: const TextStyle(fontSize: 10.5, color: kMuted)),
          ]),
        ],
      ]),
    );
  }
}
