import 'package:flutter/material.dart';

import '../core/abas.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'planejar_roteiro.dart';

class ViagensScreen extends StatelessWidget {
  const ViagensScreen({super.key, this.onGoTo});

  final ValueChanged<int>? onGoTo;

  Future<void> _planejar(BuildContext context, {String? destino}) async {
    final ok = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => PlanejarRoteiroScreen(destinoInicial: destino),
      ),
    );
    if (ok == true) onGoTo?.call(Aba.roteiro);
  }

  Widget _cartao(
    BuildContext context, {
    required Widget child,
    VoidCallback? onTap,
    double padding = 12,
  }) {
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: cardBox(context, radius: 16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(padding: EdgeInsets.all(padding), child: child),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.only(bottom: 24), children: [
      const AppHeader(),
      const Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Text(
          'Minhas Viagens',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
      ),
      ValueListenableBuilder<Plano?>(
        valueListenable: plano,
        builder: (_, p, _) => p == null
            ? const EstadoVazio(
                icone: Icons.luggage_outlined,
                titulo: 'Nada planejado',
                mensagem: 'Crie um roteiro e ele aparecerá aqui.',
              )
            : ValueListenableBuilder<bool>(
          valueListenable: roteiroIniciado,
          builder: (_, iniciado, _) => Column(children: [
            SectionHeader(iniciado ? 'Em andamento' : 'Próxima viagem'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _cartao(
                context,
                padding: 14,
                onTap: () => onGoTo?.call(Aba.roteiro),
                child: Row(children: [
                  const PhotoBox(
                    height: 64,
                    width: 64,
                    colors: [Color(0xFF6FB6E8), Color(0xFF2E8B57)],
                    icon: Icons.landscape,
                    asset: 'assets/images/rio_de_janeiro.jpg',
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Tag(
                        iniciado ? 'EM ANDAMENTO' : 'PLANEJADA',
                        color: iniciado ? kGreen : kBlue,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        p.destino,
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                      ),
                      Text(
                        '${intervalo(p)} • ${p.dias} dias',
                        style: const TextStyle(fontSize: 10.5, color: kMuted),
                      ),
                    ]),
                  ),
                  const Icon(Icons.chevron_right, color: kMuted),
                ]),
              ),
            ),
          ]),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: FilledButton.icon(
          onPressed: () => _planejar(context),
          icon: const Icon(Icons.add_location_alt_outlined, size: 20),
          label: const Text('Planejar nova viagem'),
        ),
      ),
      const SectionHeader('Planos salvos'),
      for (final r in recomendados)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: _cartao(
                context,
            onTap: () => _planejar(context, destino: r.local),
            child: Row(children: [
              PhotoBox(height: 64, width: 64, colors: r.cores, icon: r.icone, asset: r.foto),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Tag(r.dias, color: kBlue),
                  const SizedBox(height: 4),
                  Text(
                    r.titulo.replaceAll('\n', ' '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                  ),
                  Text(r.local, style: const TextStyle(fontSize: 10.5, color: kMuted)),
                ]),
              ),
              Text(r.preco, style: const TextStyle(color: kGreen, fontWeight: FontWeight.w800)),
            ]),
          ),
        ),
    ]);
  }
}
