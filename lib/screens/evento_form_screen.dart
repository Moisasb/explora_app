import 'package:flutter/material.dart';

import '../core/servicos.dart';
import '../data.dart';
import '../models/evento.dart';
import '../theme.dart';
import '../widgets.dart';

class EventoFormScreen extends StatefulWidget {
  const EventoFormScreen({super.key, this.editar});

  final Evento? editar;

  @override
  State<EventoFormScreen> createState() => _EventoFormScreenState();
}

class _EventoFormScreenState extends State<EventoFormScreen> {
  static const List<String> _categorias = [
    'Música',
    'Gastronomia',
    'Shows',
    'Esportes',
    'Cultura',
    'Outros',
  ];

  final GlobalKey<FormState> _formulario = GlobalKey<FormState>();

  late final TextEditingController _nome =
      TextEditingController(text: widget.editar?.nome ?? '');
  late final TextEditingController _local =
      TextEditingController(text: widget.editar?.local ?? '');
  late final TextEditingController _descricao =
      TextEditingController(text: widget.editar?.descricao ?? '');
  late final TextEditingController _valor = TextEditingController(
    text: _valorInicial(widget.editar?.preco ?? ''),
  );

  late String _categoria = _categoriaInicial();
  late DateTime? _data = _lerData(widget.editar?.data);
  late TimeOfDay? _inicio = _lerHorarios(widget.editar?.horario ?? '').$1;
  late TimeOfDay? _fim = _lerHorarios(widget.editar?.horario ?? '').$2;
  late bool _gratuito = (widget.editar?.preco ?? '') == 'Grátis';
  late bool _destaque = widget.editar?.destaque ?? false;
  late double? _latitude = widget.editar?.latitude;
  late double? _longitude = widget.editar?.longitude;

  String? _erroData;
  bool _obtendoLocal = false;

  bool get _editando => widget.editar != null;

  @override
  void dispose() {
    _nome.dispose();
    _local.dispose();
    _descricao.dispose();
    _valor.dispose();
    super.dispose();
  }

  String _categoriaInicial() {
    final atual = widget.editar?.categoria ?? '';
    return atual.isEmpty ? _categorias.first : atual;
  }

  static DateTime? _lerData(String? texto) {
    final m = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$').firstMatch(texto ?? '');
    if (m == null) return null;
    return DateTime(
      int.parse(m.group(3)!),
      int.parse(m.group(2)!),
      int.parse(m.group(1)!),
    );
  }

  static (TimeOfDay?, TimeOfDay?) _lerHorarios(String texto) {
    final achados = RegExp(r'(\d{1,2}):(\d{2})').allMatches(texto).toList();
    TimeOfDay? hora(RegExpMatch m) {
      final h = int.parse(m.group(1)!);
      final min = int.parse(m.group(2)!);
      if (h > 23 || min > 59) return null;
      return TimeOfDay(hour: h, minute: min);
    }

    return (
      achados.isNotEmpty ? hora(achados[0]) : null,
      achados.length > 1 ? hora(achados[1]) : null,
    );
  }

  static double? _lerValor(String texto) {
    final limpo = texto.trim().replaceAll(RegExp(r'[^0-9,.]'), '');
    if (limpo.isEmpty) return null;
    final normalizado = limpo.contains(',')
        ? limpo.replaceAll('.', '').replaceAll(',', '.')
        : limpo;
    return double.tryParse(normalizado);
  }

  static String _valorInicial(String preco) {
    if (preco == 'Grátis') return '';
    final valor = _lerValor(preco);
    if (valor == null) return '';
    return valor.toStringAsFixed(2).replaceAll('.', ',');
  }

  String _formatarHora(TimeOfDay hora) {
    String dois(int n) => n.toString().padLeft(2, '0');
    return '${dois(hora.hour)}:${dois(hora.minute)}';
  }

  String _horarioTexto() {
    final inicio = _inicio;
    final fim = _fim;
    if (inicio == null) return '';
    if (fim == null) return _formatarHora(inicio);
    return '${_formatarHora(inicio)} - ${_formatarHora(fim)}';
  }

  String _precoTexto() {
    if (_gratuito) return 'Grátis';
    final valor = _lerValor(_valor.text);
    if (valor == null) return '';
    return moeda(valor, cents: true);
  }

  Future<void> _escolherData() async {
    final hoje = DateTime.now();
    final inicial = _data ?? DateTime(hoje.year, hoje.month, hoje.day);
    final escolhida = await showDatePicker(
      context: context,
      initialDate: inicial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      helpText: 'Data do evento',
    );
    if (escolhida == null) return;
    setState(() {
      _data = escolhida;
      _erroData = null;
    });
  }

  Future<void> _escolherHora({required bool inicio}) async {
    final atual = inicio ? _inicio : _fim;
    final escolhida = await showTimePicker(
      context: context,
      initialTime: atual ?? const TimeOfDay(hour: 19, minute: 0),
      helpText: inicio ? 'Horário de início' : 'Horário de término',
    );
    if (escolhida == null) return;
    setState(() {
      if (inicio) {
        _inicio = escolhida;
      } else {
        _fim = escolhida;
      }
    });
  }

  Future<void> _usarMinhaLocalizacao() async {
    final servico = ServicosApp.of(context).localizacao;
    setState(() => _obtendoLocal = true);
    if (servico.posicao == null) await servico.solicitar();
    final posicao = servico.posicao;
    if (!mounted) return;
    setState(() {
      _obtendoLocal = false;
      if (posicao != null) {
        _latitude = posicao.latitude;
        _longitude = posicao.longitude;
      }
    });
    if (posicao == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Não foi possível obter sua localização.'),
          ),
        );
    }
  }

  Future<void> _salvar() async {
    final valido = _formulario.currentState?.validate() ?? false;
    final data = _data;
    setState(() => _erroData = data == null ? 'Escolha a data do evento.' : null);
    if (!valido || data == null) return;

    final controlador = ServicosApp.of(context).eventos;
    final mensagens = ScaffoldMessenger.of(context);
    final navegador = Navigator.of(context);
    final original = widget.editar;

    final evento = Evento(
      id: original?.id ?? 'usuario-${DateTime.now().microsecondsSinceEpoch}',
      nome: _nome.text.trim(),
      local: _local.text.trim(),
      categoria: _categoria,
      data: dmy(data),
      horario: _horarioTexto(),
      preco: _precoTexto(),
      descricao: _descricao.text.trim(),
      latitude: _latitude,
      longitude: _longitude,
      destaque: _destaque,
    );

    if (original == null) {
      await controlador.criar(evento);
    } else {
      await controlador.atualizar(evento);
    }

    mensagens
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(original == null ? 'Evento criado.' : 'Evento atualizado.'),
        ),
      );
    navegador.pop(true);
  }

  Widget _campoSelecao({
    required String rotulo,
    required IconData icone,
    required String texto,
    required bool vazio,
    required VoidCallback aoTocar,
    String? erro,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: aoTocar,
      child: InputDecorator(
        decoration: campoApp(context, rotulo: rotulo, icone: icone)
            .copyWith(errorText: erro),
        child: Text(
          texto,
          style: TextStyle(color: vazio ? kMuted : null),
        ),
      ),
    );
  }

  Widget _secaoLocalizacao() {
    final definida = _latitude != null && _longitude != null;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: cardBox(context, radius: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.place_outlined, color: kGreen, size: 20),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Localização no mapa',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              if (definida) const Tag('DEFINIDA'),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            definida
                ? 'Posição: ${_latitude!.toStringAsFixed(4)}, ${_longitude!.toStringAsFixed(4)}'
                : 'Sem localização, o evento não aparece no mapa nem entre os eventos próximos.',
            style: const TextStyle(fontSize: 12, color: kMuted),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              OutlinedButton.icon(
                onPressed: _obtendoLocal ? null : _usarMinhaLocalizacao,
                icon: _obtendoLocal
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.my_location, size: 18),
                label: const Text('Usar minha localização'),
              ),
              if (definida)
                TextButton(
                  onPressed: () => setState(() {
                    _latitude = null;
                    _longitude = null;
                  }),
                  child: const Text('Remover'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categorias = <String>{..._categorias, _categoria}.toList();

    return Scaffold(
      appBar: AppBar(title: Text(_editando ? 'Editar evento' : 'Novo evento')),
      body: Form(
        key: _formulario,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            TextFormField(
              controller: _nome,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              validator: (v) => (v ?? '').trim().length < 3
                  ? 'Informe o nome do evento.'
                  : null,
              decoration: campoApp(
                context,
                rotulo: 'Nome do evento',
                icone: Icons.event_outlined,
              ),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _categoria,
              items: [
                for (final c in categorias)
                  DropdownMenuItem(value: c, child: Text(c)),
              ],
              onChanged: (v) => setState(() => _categoria = v ?? _categoria),
              decoration: campoApp(
                context,
                rotulo: 'Categoria',
                icone: Icons.category_outlined,
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _local,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'Informe o local do evento.' : null,
              decoration: campoApp(
                context,
                rotulo: 'Local (cidade ou endereço)',
                icone: Icons.location_on_outlined,
              ),
            ),
            const SizedBox(height: 14),
            _campoSelecao(
              rotulo: 'Data',
              icone: Icons.calendar_today_outlined,
              texto: _data == null ? 'Escolher data' : dmy(_data!),
              vazio: _data == null,
              aoTocar: _escolherData,
              erro: _erroData,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _campoSelecao(
                    rotulo: 'Início',
                    icone: Icons.schedule,
                    texto: _inicio == null ? 'Opcional' : _formatarHora(_inicio!),
                    vazio: _inicio == null,
                    aoTocar: () => _escolherHora(inicio: true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _campoSelecao(
                    rotulo: 'Término',
                    icone: Icons.schedule,
                    texto: _fim == null ? 'Opcional' : _formatarHora(_fim!),
                    vazio: _fim == null,
                    aoTocar: () => _escolherHora(inicio: false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Evento gratuito'),
              value: _gratuito,
              onChanged: (v) => setState(() => _gratuito = v),
            ),
            if (!_gratuito) ...[
              TextFormField(
                controller: _valor,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (v) {
                  final texto = (v ?? '').trim();
                  if (texto.isEmpty) return null;
                  final valor = _lerValor(texto);
                  return valor == null || valor <= 0
                      ? 'Informe um valor válido.'
                      : null;
                },
                decoration: campoApp(
                  context,
                  rotulo: 'Valor do ingresso (R\$)',
                  icone: Icons.confirmation_number_outlined,
                  ajuda: 'Deixe em branco se ainda não souber.',
                ),
              ),
              const SizedBox(height: 14),
            ],
            TextFormField(
              controller: _descricao,
              minLines: 3,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
              decoration: campoApp(
                context,
                rotulo: 'Descrição',
                icone: Icons.notes_outlined,
              ),
            ),
            const SizedBox(height: 14),
            _secaoLocalizacao(),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Mostrar em destaque'),
              subtitle: const Text('Aparece no carrossel "Em destaque".'),
              value: _destaque,
              onChanged: (v) => setState(() => _destaque = v),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton.icon(
            onPressed: _salvar,
            icon: Icon(_editando ? Icons.save_outlined : Icons.add, size: 20),
            label: Text(_editando ? 'Salvar alterações' : 'Criar evento'),
          ),
        ),
      ),
    );
  }
}
