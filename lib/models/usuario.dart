class Usuario {
  const Usuario({
    required this.id,
    required this.nome,
    required this.email,
  });

  final String id;
  final String nome;
  final String email;

  String get primeiroNome {
    final partes = nome.trim().split(RegExp(r'\s+'));
    return partes.first.isEmpty ? 'viajante' : partes.first;
  }

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: '${json['id'] ?? ''}',
      nome: (json['nome'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'nome': nome, 'email': email};
}
