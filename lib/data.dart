import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

class Plano {
  const Plano({
    required this.destino,
    required this.inicio,
    required this.fim,
    required this.orcamento,
    required this.viajantes,
  });

  final String destino;
  final DateTime inicio;
  final DateTime fim;
  final double orcamento;
  final int viajantes;

  int get dias {
    final a = DateTime.utc(inicio.year, inicio.month, inicio.day);
    final b = DateTime.utc(fim.year, fim.month, fim.day);
    return b.difference(a).inDays + 1;
  }
}

final ValueNotifier<List<Plano>> roteiros = ValueNotifier<List<Plano>>(<Plano>[
  Plano(
    destino: 'Rio de Janeiro, RJ',
    inicio: DateTime(2024, 6, 3),
    fim: DateTime(2024, 6, 7),
    orcamento: 4500,
    viajantes: 2,
  ),
]);

final ValueNotifier<Plano?> plano = ValueNotifier<Plano?>(roteiros.value.first);

final ValueNotifier<bool> roteiroIniciado = ValueNotifier<bool>(false);

void criarRoteiro(Plano novo) {
  roteiros.value = [...roteiros.value, novo];
  plano.value = novo;
  roteiroIniciado.value = false;
}

void atualizarRoteiro(Plano antigo, Plano novo) {
  final lista = [...roteiros.value];
  final indice = lista.indexOf(antigo);
  if (indice < 0) {
    criarRoteiro(novo);
    return;
  }
  lista[indice] = novo;
  roteiros.value = lista;
  if (identical(plano.value, antigo)) {
    plano.value = novo;
    roteiroIniciado.value = false;
  }
}

void ativarRoteiro(Plano p) {
  if (identical(plano.value, p)) return;
  plano.value = p;
  roteiroIniciado.value = false;
}

int excluirRoteiro(Plano p) {
  final lista = [...roteiros.value];
  final indice = lista.indexOf(p);
  if (indice < 0) return -1;
  lista.removeAt(indice);
  roteiros.value = lista;
  if (identical(plano.value, p)) {
    plano.value = lista.isEmpty ? null : lista.last;
    roteiroIniciado.value = false;
  }
  return indice;
}

void restaurarRoteiro(Plano p, int indice, {bool ativar = false}) {
  final lista = [...roteiros.value];
  final posicao = indice > lista.length ? lista.length : indice;
  lista.insert(posicao, p);
  roteiros.value = lista;
  if (ativar) {
    plano.value = p;
    roteiroIniciado.value = false;
  }
}

enum Status { concluido, agora, programado }

class Atividade {
  const Atividade({
    required this.hora,
    required this.duracao,
    required this.titulo,
    required this.descricao,
    required this.status,
    required this.custo,
    required this.direita,
    required this.ponto,
    this.nota,
    this.notaIcone = Icons.info_outline,
    this.foto,
    this.legendaFoto,
  });

  final String hora;
  final String duracao;
  final String titulo;
  final String descricao;
  final Status status;

  final String custo;

  final String direita;

  final LatLng ponto;

  final String? nota;
  final IconData notaIcone;
  final String? foto;
  final String? legendaFoto;
}

const List<Atividade> atividades = <Atividade>[
  Atividade(
    hora: '08:30',
    duracao: '1h30',
    titulo: 'Café da manhã na Confeitaria Colombo',
    descricao: 'Café colonial no centro histórico do Rio.',
    status: Status.concluido,
    custo: 'R\$ 65,00',
    direita: 'Finalizado',
    ponto: LatLng(-22.9035, -43.1824),
  ),
  Atividade(
    hora: '10:00',
    duracao: '1h00',
    titulo: 'Escadaria Selarón',
    descricao: 'Visita à famosa escadaria de azulejos coloridos, na Lapa.',
    status: Status.concluido,
    custo: 'Gratuito',
    direita: 'Finalizado',
    ponto: LatLng(-22.9153, -43.1795),
  ),
  Atividade(
    hora: '13:00',
    duracao: '3h00',
    titulo: 'Bondinho do Pão de Açúcar',
    descricao: 'Passeio de bondinho até o Morro da Urca e o Pão de Açúcar, '
        'com vista panorâmica da Baía de Guanabara.',
    status: Status.agora,
    custo: 'R\$ 190,00',
    direita: '2,1 km de você',
    ponto: LatLng(-22.9519, -43.1658),
    foto: 'assets/images/pao_de_acucar.jpg',
    legendaFoto: 'Bondinho do Pão de Açúcar',
  ),
  Atividade(
    hora: '15:30',
    duracao: '2h00',
    titulo: 'Cristo Redentor',
    descricao: 'Subida ao Corcovado para visitar o monumento.',
    status: Status.programado,
    custo: 'R\$ 110,00',
    direita: '9,8 km',
    ponto: LatLng(-22.9519, -43.2105),
    nota: 'Dica: reserve o ingresso com antecedência para evitar filas.',
    notaIcone: Icons.lightbulb_outline,
  ),
  Atividade(
    hora: '18:00',
    duracao: '1h30',
    titulo: 'Pôr do sol no Arpoador',
    descricao: 'Fim de tarde na pedra do Arpoador, entre Ipanema e Copacabana.',
    status: Status.programado,
    custo: 'Gratuito',
    direita: '7,4 km',
    ponto: LatLng(-22.9894, -43.1909),
  ),
  Atividade(
    hora: '20:00',
    duracao: '2h00',
    titulo: 'Jantar em Ipanema',
    descricao: 'Jantar com culinária brasileira perto da praia.',
    status: Status.programado,
    custo: 'R\$ 150,00',
    direita: '1,2 km',
    ponto: LatLng(-22.9838, -43.2096),
    nota: 'Reserva sugerida para sextas-feiras.',
    notaIcone: Icons.event_available,
  ),
];

class Recomendado {
  const Recomendado({
    required this.titulo,
    required this.local,
    required this.dias,
    required this.preco,
    required this.cores,
    required this.icone,
    this.foto,
    this.categorias = const [],
  });

  final String titulo;
  final String local;
  final String dias;
  final String preco;
  final List<Color> cores;
  final IconData icone;
  final String? foto;

  final List<String> categorias;
}

const List<Recomendado> recomendados = <Recomendado>[
  Recomendado(
    titulo: 'Rio de Janeiro\nCidade Maravilhosa',
    local: 'Rio de Janeiro, RJ',
    dias: '5 dias',
    preco: 'R\$ 2.890',
    cores: [Color(0xFF6FB6E8), Color(0xFF2E8B57)],
    icone: Icons.landscape,
    foto: 'assets/images/rio_de_janeiro.jpg',
    categorias: ['Praias', 'Cultura'],
  ),
  Recomendado(
    titulo: 'Gramado\nSerra Gaúcha',
    local: 'Gramado, RS',
    dias: '4 dias',
    preco: 'R\$ 2.350',
    cores: [Color(0xFF7B5EA7), Color(0xFFE08A4A)],
    icone: Icons.terrain,
    categorias: ['Gastronomia', 'Cultura'],
  ),
  Recomendado(
    titulo: 'Fernando de Noronha\nParaíso Ecológico',
    local: 'Fernando de Noronha, PE',
    dias: '6 dias',
    preco: 'R\$ 5.490',
    cores: [Color(0xFF2E8B57), Color(0xFF6FB6E8)],
    icone: Icons.beach_access,
    categorias: ['Praias', 'Ecoturismo'],
  ),
  Recomendado(
    titulo: 'Foz do Iguaçu\nCataratas',
    local: 'Foz do Iguaçu, PR',
    dias: '3 dias',
    preco: 'R\$ 1.980',
    cores: [Color(0xFF1F5FBF), Color(0xFF4CAF7A)],
    icone: Icons.water,
    categorias: ['Ecoturismo'],
  ),
];

class Popular {
  const Popular({required this.titulo, required this.descricao});

  final String titulo;
  final String descricao;
}

const List<Popular> populares = <Popular>[
  Popular(
    titulo: 'Festivais de Música',
    descricao: 'Shows e festivais ao ar livre pelo Brasil.',
  ),
  Popular(
    titulo: 'Rota Gastronômica',
    descricao: 'Sabores regionais e festivais de culinária.',
  ),
  Popular(
    titulo: 'Natureza e Aventura',
    descricao: 'Trilhas, cachoeiras e esportes ao ar livre.',
  ),
];

const List<String> _meses = [
  'Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun',
  'Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez',
];

String _dois(int n) => n.toString().padLeft(2, '0');

String moeda(double valor, {bool cents = false}) {
  final fixo = valor.abs().toStringAsFixed(cents ? 2 : 0);
  final partes = fixo.split('.');
  final inteiro = partes[0];

  final milhares = StringBuffer();
  for (var i = 0; i < inteiro.length; i++) {
    final restantes = inteiro.length - i;
    milhares.write(inteiro[i]);
    if (restantes > 1 && restantes % 3 == 1) milhares.write('.');
  }

  final sinal = valor < 0 ? '-' : '';
  final centavos = cents ? ',${partes[1]}' : '';
  return '${sinal}R\$ $milhares$centavos';
}

String dmy(DateTime d) => '${_dois(d.day)}/${_dois(d.month)}/${d.year}';

String intervalo(Plano p, {bool capital = false}) {
  String mes(DateTime d) {
    final nome = _meses[d.month - 1];
    return capital ? nome : nome.toLowerCase();
  }

  final i = p.inicio;
  final f = p.fim;

  if (i.year == f.year && i.month == f.month) {
    return '${_dois(i.day)}–${_dois(f.day)} ${mes(f)} ${f.year}';
  }
  if (i.year == f.year) {
    return '${_dois(i.day)} ${mes(i)}–${_dois(f.day)} ${mes(f)} ${f.year}';
  }
  return '${_dois(i.day)} ${mes(i)} ${i.year}–'
      '${_dois(f.day)} ${mes(f)} ${f.year}';
}
