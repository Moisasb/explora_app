import 'package:flutter/widgets.dart';

import '../services/eventos_controller.dart';
import '../services/localizacao_service.dart';

class ServicosApp extends InheritedWidget {
  const ServicosApp({
    super.key,
    required this.eventos,
    required this.localizacao,
    required super.child,
  });

  final EventosController eventos;
  final LocalizacaoService localizacao;

  static ServicosApp of(BuildContext context) {
    final servicos = context.getInheritedWidgetOfExactType<ServicosApp>();
    assert(servicos != null, 'ServicosApp não encontrado na árvore de widgets.');
    return servicos!;
  }

  @override
  bool updateShouldNotify(ServicosApp oldWidget) => false;
}
