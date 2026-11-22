import 'package:flutter/material.dart';

import '../core/servicos.dart';
import '../models/evento.dart';
import 'evento_form_screen.dart';

Future<void> abrirNovoEvento(BuildContext context) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => const EventoFormScreen()),
  );
}

Future<void> abrirEdicaoEvento(BuildContext context, Evento evento) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => EventoFormScreen(editar: evento)),
  );
}

Future<bool> excluirEvento(BuildContext context, Evento evento) async {
  final controlador = ServicosApp.of(context).eventos;
  final confirmar = await showDialog<bool>(
    context: context,
    builder: (contexto) => AlertDialog(
      title: const Text('Excluir evento?'),
      content: Text('"${evento.nome}" será removido da sua lista.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(contexto, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFD32F2F),
          ),
          onPressed: () => Navigator.pop(contexto, true),
          child: const Text('Excluir'),
        ),
      ],
    ),
  );
  if (confirmar != true || !context.mounted) return false;

  final mensagens = ScaffoldMessenger.of(context);
  final doUsuario = await controlador.excluir(evento);
  mensagens
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: const Text('Evento excluído.'),
        action: SnackBarAction(
          label: 'Desfazer',
          onPressed: () => controlador.restaurar(evento, doUsuario: doUsuario),
        ),
      ),
    );
  return true;
}
