import 'package:flutter/material.dart';

class Evento {
  const Evento({
    required this.id,
    required this.nome,
    required this.local,
    required this.categoria,
    required this.data,
    this.horario = '',
    this.preco = '',
    this.descricao = '',
    this.latitude,
    this.longitude,
    this.destaque = false,
  });

  final String id;
  final String nome;
  final String local;
  final String categoria;
  final String data;
  final String horario;
  final String preco;
  final String descricao;
  final double? latitude;
  final double? longitude;
  final bool destaque;

  bool get temLocalizacao => latitude != null && longitude != null;

  Map<String, dynamic> toJson() => {
        'id': id,
        'nome': nome,
        'local': local,
        'categoria': categoria,
        'data': data,
        'horario': horario,
        'preco': preco,
        'descricao': descricao,
        'latitude': latitude,
        'longitude': longitude,
        'destaque': destaque,
      };

  Evento copyWith({
    String? nome,
    String? local,
    String? categoria,
    String? data,
    String? horario,
    String? preco,
    String? descricao,
    double? latitude,
    double? longitude,
    bool? destaque,
    bool limparLocalizacao = false,
  }) {
    return Evento(
      id: id,
      nome: nome ?? this.nome,
      local: local ?? this.local,
      categoria: categoria ?? this.categoria,
      data: data ?? this.data,
      horario: horario ?? this.horario,
      preco: preco ?? this.preco,
      descricao: descricao ?? this.descricao,
      latitude: limparLocalizacao ? null : (latitude ?? this.latitude),
      longitude: limparLocalizacao ? null : (longitude ?? this.longitude),
      destaque: destaque ?? this.destaque,
    );
  }

  IconData get icone => iconePorCategoria(categoria);

  factory Evento.fromJson(Map<String, dynamic> json) {
    final nome = _texto(json['nome']);
    final id = _texto(json['id']);
    return Evento(
      id: id.isNotEmpty ? id : nome,
      nome: nome,
      local: _texto(json['local']),
      categoria: _texto(json['categoria']),
      data: formatarData(_texto(json['data'])),
      horario: _texto(json['horario']),
      preco: _formatarPreco(json['preco']),
      descricao: _texto(json['descricao']),
      latitude: _numero(json['latitude']),
      longitude: _numero(json['longitude']),
      destaque: json['destaque'] == true,
    );
  }

  static String formatarData(String bruto) {
    final data = DateTime.tryParse(bruto);
    if (data == null || !bruto.contains('-')) return bruto;
    String dois(int n) => n.toString().padLeft(2, '0');
    return '${dois(data.day)}/${dois(data.month)}/${data.year}';
  }

  static IconData iconePorCategoria(String categoria) {
    final c = categoria.toLowerCase();
    if (c.contains('música') || c.contains('musica')) return Icons.music_note;
    if (c.contains('gastro')) return Icons.restaurant;
    if (c.contains('show')) return Icons.mic;
    if (c.contains('esporte')) return Icons.directions_run;
    if (c.contains('cultura') || c.contains('arte')) return Icons.palette;
    return Icons.event;
  }

  static String _texto(dynamic valor) => valor == null ? '' : '$valor';

  static double? _numero(dynamic valor) {
    if (valor is num) return valor.toDouble();
    if (valor is String) return double.tryParse(valor.replaceAll(',', '.'));
    return null;
  }

  static String _formatarPreco(dynamic valor) {
    if (valor is num) {
      if (valor == 0) return 'Grátis';
      return 'R\$ ${valor.toStringAsFixed(2).replaceAll('.', ',')}';
    }
    return _texto(valor);
  }
}
