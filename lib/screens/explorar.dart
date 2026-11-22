import 'package:flutter/material.dart';
import 'package:explora_app/core/abas.dart';
import 'package:explora_app/data.dart';
import 'package:explora_app/theme.dart';
import 'package:explora_app/widgets.dart';
import '../services/eventos_controller.dart';
import '../services/favoritos_service.dart';
import '../services/localizacao_service.dart';
import 'acoes_evento.dart';
import 'perto_de_voce.dart';
import 'planejar_roteiro.dart';

class ExplorarScreen extends StatefulWidget {
  final ValueChanged<int> onGoTo;
  final LocalizacaoService localizacao;
  final EventosController eventos;
  final FavoritosService favoritos;
  const ExplorarScreen({
    super.key,
    required this.onGoTo,
    required this.localizacao,
    required this.eventos,
    required this.favoritos,
  });
  @override
  State<ExplorarScreen> createState() => _ExplorarScreenState();
}

class _ExplorarScreenState extends State<ExplorarScreen> {
  String _chip = 'Todos';
  final _busca = TextEditingController();

  @override
  void dispose() {
    _busca.dispose();
    super.dispose();
  }

  Future<void> _montar({String? destino}) async {
    final ok = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => PlanejarRoteiroScreen(destinoInicial: destino)));
    if (ok == true) widget.onGoTo(Aba.roteiro);
  }

  List<Recomendado> get _recomendados {
    final texto = _busca.text.toLowerCase().trim();
    return recomendados.where((r) {
      final okChip = _chip == 'Todos' || r.categorias.contains(_chip);
      final okBusca = texto.isEmpty || r.titulo.toLowerCase().contains(texto) || r.local.toLowerCase().contains(texto);
      return okChip && okBusca;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final lista = _recomendados;
    return ListView(padding: const EdgeInsets.only(bottom: 24), children: [
      const AppHeader(),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: TextField(
          controller: _busca,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Buscar destinos, roteiros, cidades...',
            hintStyle: const TextStyle(fontSize: 13, color: kMuted),
            prefixIcon: const Icon(Icons.search, color: kMuted),
            filled: true, fillColor: context.superficie,
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: kBorder)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: kBorder)),
          ),
        ),
      ),
      const SizedBox(height: 12),
      SizedBox(
        height: 36,
        child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16), children: [
          _chipBtn('Filtros', icon: Icons.tune, fixedBlue: true),
          for (final c in ['Todos', 'Praias', 'Ecoturismo', 'Cultura', 'Gastronomia']) _chipBtn(c),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(colors: [Color(0xFF0F7A45), Color(0xFF0B6B3A)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(6)),
              child: const Text('NOVO', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800)),
            ),
            const SizedBox(height: 8),
            Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              const Expanded(
                child: Text('Crie seu Roteiro Inteligente', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
              ),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: kGreen, minimumSize: const Size(0, 40), padding: const EdgeInsets.symmetric(horizontal: 22)),
                onPressed: _montar,
                child: const Text('Montar'),
              ),
            ]),
            const SizedBox(height: 4),
            const Text('Otimize tempo, trajetos e ingressos em um clique.', style: TextStyle(color: Colors.white70, fontSize: 11.5)),
          ]),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
        child: ValueListenableBuilder<Plano?>(
          valueListenable: plano,
          builder: (_, p, _) => p == null
              ? _SemViagem(onPlanejar: _montar)
              : ValueListenableBuilder<bool>(
                  valueListenable: roteiroIniciado,
                  builder: (_, ini, _) => _ViagemCard(p: p, iniciado: ini, onVer: () => widget.onGoTo(Aba.roteiro)),
                ),
        ),
      ),
      PertoDeVoce(
        localizacao: widget.localizacao,
        eventos: widget.eventos,
        favoritos: widget.favoritos,
        onVerTodos: () => widget.onGoTo(Aba.eventos),
        onCriar: () => abrirNovoEvento(context),
      ),
      SectionHeader('Recomendados Para Você',
          subtitle: 'Planos de viagens selecionados pelo seu perfil',
          trailing: GestureDetector(onTap: () => widget.onGoTo(Aba.viagens), child: const Text('Ver todos ›', style: TextStyle(color: kBlue, fontWeight: FontWeight.w700, fontSize: 12)))),
      if (lista.isEmpty)
        const Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: Text('Nenhum destino encontrado.', style: TextStyle(color: kMuted))),
        )
      else
      SizedBox(
        height: 282,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: lista.length,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (_, i) => _RecomendadoCard(lista[i], onTap: () => _montar(destino: lista[i].local)),
        ),
      ),
      SectionHeader('Roteiros Populares',
          subtitle: 'Próximos destinos prontos para viajar',
          trailing: const Icon(Icons.tune, color: kGreen)),
      for (final p in populares)
        Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 10), child: _PopularCard(p, onTap: _montar)),
    ]);
  }

  Widget _chipBtn(String label, {IconData? icon, bool fixedBlue = false}) {
    final selected = !fixedBlue && _chip == label;
    final filled = fixedBlue || selected;
    final bg = fixedBlue ? kBlue : (selected ? const Color(0xFF0B3D91) : context.superficie);
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: fixedBlue ? null : () => setState(() => _chip = label),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20), border: filled ? null : Border.all(color: kBorder)),
          child: Row(children: [
            if (icon != null) ...[Icon(icon, size: 14, color: Colors.white), const SizedBox(width: 6)],
            Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: filled ? Colors.white : null)),
          ]),
        ),
      ),
    );
  }
}

class _RecomendadoCard extends StatelessWidget {
  final Recomendado r;
  final VoidCallback onTap;
  const _RecomendadoCard(this.r, {required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
        width: 220,
        clipBehavior: Clip.antiAlias,
        decoration: cardBox(context, radius: 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Stack(children: [
            PhotoBox(height: 150, width: double.infinity, colors: r.cores, icon: r.icone, radius: BorderRadius.zero, asset: r.foto),
            Positioned(left: 10, top: 10, child: Tag(r.dias, solid: true)),
            Positioned(
              right: 10, top: 10,
              child: CircleAvatar(radius: 14, backgroundColor: Colors.white70, child: const Icon(Icons.favorite_border, size: 15, color: kMuted)),
            ),
          ]),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(height: 38, child: Text(r.titulo, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14))),
              const SizedBox(height: 4),
              Row(children: [
                const Icon(Icons.location_on_outlined, size: 12, color: kGreen),
                const SizedBox(width: 3),
                Expanded(child: Text(r.local, style: const TextStyle(fontSize: 10.5, color: kMuted))),
              ]),
              const Divider(height: 18),
              Row(children: [
                const Text('A partir de', style: TextStyle(fontSize: 10, color: kMuted)),
                const Spacer(),
                Text(r.preco, style: const TextStyle(color: kGreen, fontWeight: FontWeight.w800, fontSize: 15)),
              ]),
            ]),
          ),
        ]),
      ));
}

class _PopularCard extends StatelessWidget {
  final Popular p;
  final VoidCallback onTap;
  const _PopularCard(this.p, {required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
        padding: const EdgeInsets.all(12),
        decoration: cardBox(context, radius: 16),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.titulo, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                const SizedBox(height: 4),
                Text(p.descricao, style: const TextStyle(fontSize: 11, color: kMuted)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: kMuted),
        ]),
      ));
}

class _ViagemCard extends StatelessWidget {
  final Plano p;
  final bool iniciado;
  final VoidCallback onVer;
  const _ViagemCard({required this.p, required this.iniciado, required this.onVer});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: cardBox(context, radius: 16),
      child: Row(children: [
        const PhotoBox(
          height: 64, width: 64,
          colors: [Color(0xFF6FB6E8), Color(0xFF2E8B57)],
          icon: Icons.landscape,
          asset: 'assets/images/rio_de_janeiro.jpg',
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Tag(iniciado ? 'EM ANDAMENTO' : 'PLANEJADA', color: iniciado ? kGreen : kBlue),
            const SizedBox(height: 4),
            Text(p.destino, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            Text('${intervalo(p)} • ${p.dias} dias', style: const TextStyle(fontSize: 10.5, color: kMuted)),
          ]),
        ),
        TextButton(onPressed: onVer, child: const Text('Ver roteiro')),
      ]),
    );
  }
}

class _SemViagem extends StatelessWidget {
  final VoidCallback onPlanejar;
  const _SemViagem({required this.onPlanejar});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: cardBox(context, radius: 16),
      child: Row(children: [
        Container(
          width: 64, height: 64,
          decoration: BoxDecoration(color: kGreenLight, borderRadius: BorderRadius.circular(12)),
          child: const Icon(Icons.add_location_alt_outlined, color: kGreen, size: 30),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Nada planejado', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            Text('Crie um roteiro para vê-lo aqui.', style: TextStyle(fontSize: 10.5, color: kMuted)),
          ]),
        ),
        TextButton(onPressed: onPlanejar, child: const Text('Criar roteiro')),
      ]),
    );
  }
}
