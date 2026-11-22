class Validadores {
  Validadores._();

  static final RegExp _regexEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? email(String? valor) {
    final texto = (valor ?? '').trim();
    if (texto.isEmpty) return 'Informe seu e-mail.';
    if (!_regexEmail.hasMatch(texto)) return 'Informe um e-mail válido.';
    return null;
  }

  static String? senhaLogin(String? valor) {
    if ((valor ?? '').isEmpty) return 'Informe sua senha.';
    return null;
  }

  static String? senhaCadastro(String? valor) {
    final texto = valor ?? '';
    if (texto.isEmpty) return 'Crie uma senha.';
    if (texto.length < 8) return 'A senha deve ter pelo menos 8 caracteres.';
    return null;
  }

  static String? nome(String? valor) {
    if ((valor ?? '').trim().length < 2) return 'Informe seu nome.';
    return null;
  }
}
