import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets.dart';

class PlanejarRoteiroScreen extends StatefulWidget {
  final String? destinoInicial;
  final Plano? editar;
  const PlanejarRoteiroScreen({super.key, this.destinoInicial, this.editar});
  @override
  State<PlanejarRoteiroScreen> createState() => _PlanejarRoteiroScreenState();
}

class _PlanejarRoteiroScreenState extends State<PlanejarRoteiroScreen> {
  static Plano get _padrao {
    final hoje = DateTime.now();
    final inicio = DateTime(hoje.year, hoje.month, hoje.day);
    return Plano(
      destino: 'Rio de Janeiro, RJ',
      inicio: inicio,
      fim: inicio.add(const Duration(days: 4)),
      orcamento: 3000,
      viajantes: 2,
    );
  }

  Plano get _base => widget.editar ?? plano.value ?? _padrao;

  final _scroll = ScrollController();
  late final _destino = TextEditingController(text: widget.destinoInicial ?? _base.destino);
  late final _orc = TextEditingController(text: moeda(_base.orcamento, cents: true));
  late DateTime _ini = _base.inicio, _fim = _base.fim;
  late int _viajantes = _base.viajantes;
  String _periodo = 'Manhã e Tarde';

  static const _interesses = <(String, IconData)>[
    ('Cinema', Icons.movie_outlined), ('Arte', Icons.palette_outlined), ('Esportes', Icons.directions_run),
    ('Festivais', Icons.celebration_outlined), ('Gastronomia', Icons.restaurant), ('Música', Icons.music_note),
    ('Teatro', Icons.theater_comedy_outlined), ('História', Icons.history_edu), ('Natureza', Icons.park_outlined),
  ];
  final _sel = <String>{'Cinema', 'Arte', 'Esportes', 'Festivais', 'Gastronomia', 'Música'};

  @override
  void dispose() { _destino.dispose(); _orc.dispose(); _scroll.dispose(); super.dispose(); }

  double get _orcValor =>
      double.tryParse(_orc.text.replaceAll(RegExp(r'[^0-9,]'), '').replaceAll(',', '.')) ?? _base.orcamento;

  Plano get _rascunho => Plano(destino: _destino.text.isEmpty ? 'Rio de Janeiro, RJ' : _destino.text, inicio: _ini, fim: _fim, orcamento: _orcValor, viajantes: _viajantes);

  Future<void> _pick(bool inicio) async {
    final d = await showDatePicker(
      context: context,
      initialDate: inicio ? _ini : _fim,
      firstDate: DateTime(2024), lastDate: DateTime(2030),
    );
    if (d == null) return;
    setState(() {
      if (inicio) { _ini = d; if (_fim.isBefore(d)) _fim = d; } else { _fim = d.isBefore(_ini) ? _ini : d; }
    });
  }

  InputDecoration _pill(IconData icon, {String? hint}) {
    OutlineInputBorder b() => OutlineInputBorder(borderRadius: BorderRadius.circular(28), borderSide: const BorderSide(color: kGreen, width: 1.5));
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: kGreen, size: 20),
      filled: true, fillColor: context.superficie,
      contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      border: b(), enabledBorder: b(), focusedBorder: b(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = _rascunho;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: estiloBarraStatus(context),
      child: Scaffold(
      body: SafeArea(
        child: Column(children: [
          AppHeader(onBack: () => Navigator.pop(context)),
          Expanded(
            child: ListView(controller: _scroll, padding: const EdgeInsets.fromLTRB(16, 4, 16, 16), children: [
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(color: kGreenLight, borderRadius: BorderRadius.circular(20)),
                  child: const Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.flight, size: 14, color: kGreen), SizedBox(width: 6),
                    Text('Planejar Roteiro', style: TextStyle(color: kGreen, fontWeight: FontWeight.w800, fontSize: 12)),
                  ]),
                ),
              ),
              const SizedBox(height: 14),
              const Text('Informe os detalhes da sua viagem\npara criarmos o roteiro perfeito.',
                  textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, height: 1.25)),
              const SizedBox(height: 8),
              const Text('Curadoria inteligente sob medida com base no seu\nperfil, datas e orçamento planejado.',
                  textAlign: TextAlign.center, style: TextStyle(fontSize: 11.5, color: kMuted)),
              ValueListenableBuilder<List<Plano>>(
                valueListenable: roteiros,
                builder: (_, lista, _) => lista.isEmpty
                    ? const SizedBox(height: 16)
                    : Column(children: [
                        const SizedBox(height: 6),
                        TextButton.icon(
                          onPressed: _irParaRoteiros,
                          icon: const Icon(Icons.folder_open_outlined, size: 18),
                          label: Text('Meus roteiros (${lista.length})'),
                        ),
                        const SizedBox(height: 6),
                      ]),
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: cardBox(context, radius: 16),
                child: Row(children: [
                  Container(
                    width: 42, height: 42,
                    decoration: BoxDecoration(color: kGreenLight, borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.travel_explore, color: kGreen),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(r.destino, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                      Text('${intervalo(r, capital: true)} • ${r.dias} dias', style: const TextStyle(fontSize: 10.5, color: kMuted)),
                    ]),
                  ),
                  Text(moeda(r.orcamento), style: const TextStyle(color: kBlue, fontWeight: FontWeight.w800, fontSize: 15)),
                ]),
              ),
              const SizedBox(height: 14),
              TextField(controller: _destino, onChanged: (_) => setState(() {}), decoration: _pill(Icons.navigation_outlined, hint: 'Destino')),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: InkWell(onTap: () => _pick(true), child: InputDecorator(decoration: _pill(Icons.calendar_today_outlined), child: Text(dmy(_ini), style: const TextStyle(fontSize: 13))))),
                const SizedBox(width: 10),
                Expanded(child: InkWell(onTap: () => _pick(false), child: InputDecorator(decoration: _pill(Icons.event_available_outlined), child: Text(dmy(_fim), style: const TextStyle(fontSize: 13))))),
              ]),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _periodo,
                decoration: _pill(Icons.access_time),
                icon: const Icon(Icons.keyboard_arrow_down),
                items: [for (final o in ['Manhã', 'Tarde', 'Noite', 'Manhã e Tarde', 'Dia todo']) DropdownMenuItem(value: o, child: Text(o, style: const TextStyle(fontSize: 13)))],
                onChanged: (v) => setState(() => _periodo = v ?? _periodo),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _orc, keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: _pill(Icons.payments_outlined),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: cardBox(context, radius: 16),
                child: Row(children: [
                  Container(
                    width: 38, height: 38,
                    decoration: BoxDecoration(color: kBlueLight, borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.groups_outlined, color: kBlue, size: 20),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Viajantes', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                      Text('Adultos ou acompanhantes', style: TextStyle(fontSize: 10, color: kMuted)),
                    ]),
                  ),
                  _stepper(Icons.remove, false, () => setState(() => _viajantes = (_viajantes - 1).clamp(1, 20))),
                  Padding(padding: const EdgeInsets.symmetric(horizontal: 14), child: Text('$_viajantes', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
                  _stepper(Icons.add, true, () => setState(() => _viajantes = (_viajantes + 1).clamp(1, 20))),
                ]),
              ),
              const SizedBox(height: 16),
              Row(children: [
                const Text('Seus Interesses', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                const Spacer(),
                Text('${_sel.length} SELECIONADOS', style: const TextStyle(color: kBlue, fontWeight: FontWeight.w800, fontSize: 10)),
              ]),
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final (nome, icone) in _interesses) _interesseChip(nome, icone),
              ]),
              const SizedBox(height: 26),
              _secaoRoteiros(),
            ]),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            decoration: BoxDecoration(color: context.superficie, border: const Border(top: BorderSide(color: kBorder))),
            child: FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              icon: Icon(widget.editar == null ? Icons.auto_awesome : Icons.save_outlined, size: 18),
              label: Text(widget.editar == null ? 'Gerar Roteiro' : 'Salvar alterações'),
              onPressed: _salvar,
            ),
          ),
        ]),
      ),
    ));
  }

  void _salvar() {
    final original = widget.editar;
    if (original == null) {
      criarRoteiro(_rascunho);
    } else {
      atualizarRoteiro(original, _rascunho);
    }
    Navigator.pop(context, true);
  }

  void _irParaRoteiros() {
    if (!_scroll.hasClients) return;
    _scroll.animateTo(
      _scroll.position.maxScrollExtent,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
    );
  }

  void _irParaFormulario() {
    if (!_scroll.hasClients) return;
    _scroll.animateTo(
      0,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
    );
  }

  void _editarRoteiro(Plano p) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<bool>(builder: (_) => PlanejarRoteiroScreen(editar: p)),
    );
  }

  void _abrirRoteiro(Plano p) {
    ativarRoteiro(p);
    Navigator.pop(context, true);
  }

  Future<void> _excluir(Plano p) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: const Text('Excluir roteiro?'),
        content: Text('O roteiro para ${p.destino} (${intervalo(p, capital: true)}) será removido.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(contexto, false), child: const Text('Cancelar')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFD32F2F)),
            onPressed: () => Navigator.pop(contexto, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmar != true || !mounted) return;
    final eraAtivo = identical(plano.value, p);
    final indice = excluirRoteiro(p);
    if (indice < 0) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Roteiro excluído.'),
          action: SnackBarAction(
            label: 'Desfazer',
            onPressed: () => restaurarRoteiro(p, indice, ativar: eraAtivo),
          ),
        ),
      );
  }

  Widget _secaoRoteiros() {
    return ValueListenableBuilder<List<Plano>>(
      valueListenable: roteiros,
      builder: (_, lista, _) => ValueListenableBuilder<Plano?>(
        valueListenable: plano,
        builder: (_, atual, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Text('Roteiros criados', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
              const Spacer(),
              Text('${lista.length}', style: const TextStyle(color: kBlue, fontWeight: FontWeight.w800, fontSize: 12)),
            ]),
            const SizedBox(height: 10),
            if (lista.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: cardBox(context, radius: 16),
                child: Column(children: [
                  const Text(
                    'Nada planejado ainda.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Preencha os dados acima e toque em Gerar Roteiro.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: kMuted),
                  ),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    onPressed: _irParaFormulario,
                    icon: const Icon(Icons.add, size: 20),
                    label: const Text('Criar roteiro'),
                  ),
                ]),
              )
            else
              for (final p in lista.reversed) _cartaoRoteiro(p, identical(p, atual)),
          ],
        ),
      ),
    );
  }

  Widget _cartaoRoteiro(Plano p, bool ativo) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: cardBox(context, radius: 16, border: ativo ? kGreen : kBorder, bw: ativo ? 1.5 : 1),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _abrirRoteiro(p),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
              child: Row(children: [
                Container(
                  width: 42, height: 42,
                  decoration: BoxDecoration(color: kGreenLight, borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.travel_explore, color: kGreen),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Flexible(
                        child: Text(
                          p.destino,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                        ),
                      ),
                      if (ativo) ...[const SizedBox(width: 6), const Tag('ATUAL')],
                    ]),
                    Text(
                      '${intervalo(p, capital: true)} • ${p.dias} dias • ${p.viajantes} ${p.viajantes == 1 ? 'viajante' : 'viajantes'}',
                      style: const TextStyle(fontSize: 10.5, color: kMuted),
                    ),
                    Text(moeda(p.orcamento), style: const TextStyle(color: kBlue, fontWeight: FontWeight.w800, fontSize: 13)),
                  ]),
                ),
                IconButton(
                  tooltip: 'Editar roteiro',
                  onPressed: () => _editarRoteiro(p),
                  icon: const Icon(Icons.edit_outlined, color: kBlue),
                ),
                IconButton(
                  tooltip: 'Excluir roteiro',
                  onPressed: () => _excluir(p),
                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _stepper(IconData icon, bool filled, VoidCallback onTap) => InkResponse(
        onTap: onTap,
        child: Container(
          width: 32, height: 32,
          decoration: BoxDecoration(color: filled ? kBlue : context.superficie, shape: BoxShape.circle, border: Border.all(color: kBlue, width: 1.5)),
          child: Icon(icon, size: 18, color: filled ? Colors.white : kBlue),
        ),
      );

  Widget _interesseChip(String nome, IconData icone) {
    final on = _sel.contains(nome);
    return GestureDetector(
      onTap: () => setState(() => on ? _sel.remove(nome) : _sel.add(nome)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(color: on ? kBlue : context.superficie, borderRadius: BorderRadius.circular(22), border: on ? null : Border.all(color: kBorder)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icone, size: 15, color: on ? Colors.white : kMuted),
          const SizedBox(width: 6),
          Text(nome, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: on ? Colors.white : null)),
        ]),
      ),
    );
  }
}
