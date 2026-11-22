import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/abas.dart';
import '../services/auth_service.dart';
import '../services/eventos_controller.dart';
import '../services/favoritos_service.dart';
import '../services/localizacao_service.dart';
import '../services/tema_service.dart';
import '../theme.dart';
import 'explorar.dart';
import 'home_screen.dart';
import 'perfil.dart';
import 'roteiro.dart';
import 'viagens.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.auth,
    required this.favoritos,
    required this.eventos,
    required this.tema,
    required this.localizacao,
  });

  final AuthService auth;
  final FavoritosService favoritos;
  final EventosController eventos;
  final TemaService tema;
  final LocalizacaoService localizacao;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _indice = Aba.explorar;
  final Set<int> _visitadas = {Aba.explorar};

  void _ir(int indice) {
    setState(() {
      _indice = indice;
      _visitadas.add(indice);
    });
  }

  Widget _aba(int indice) {
    if (!_visitadas.contains(indice)) return const SizedBox.shrink();

    switch (indice) {
      case Aba.explorar:
        return ExplorarScreen(
          onGoTo: _ir,
          localizacao: widget.localizacao,
          eventos: widget.eventos,
          favoritos: widget.favoritos,
        );
      case Aba.eventos:
        return HomeScreen(
          auth: widget.auth,
          favoritos: widget.favoritos,
          eventos: widget.eventos,
          localizacao: widget.localizacao,
        );
      case Aba.roteiro:
        return RoteiroScreen(onBack: () => _ir(Aba.explorar));
      case Aba.viagens:
        return ViagensScreen(onGoTo: _ir);
      default:
        return PerfilScreen(
          auth: widget.auth,
          favoritos: widget.favoritos,
          eventos: widget.eventos,
          tema: widget.tema,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _indice == Aba.explorar,
      onPopInvokedWithResult: (voltou, _) {
        if (!voltou) _ir(Aba.explorar);
      },
      child: Scaffold(
        body: AnnotatedRegion<SystemUiOverlayStyle>(
          value: estiloBarraStatus(context),
          child: IndexedStack(
            index: _indice,
            sizing: StackFit.expand,
            children: [for (var i = 0; i < 5; i++) _aba(i)],
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _indice,
          onDestinationSelected: _ir,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(Icons.explore),
              label: 'Explorar',
            ),
            NavigationDestination(
              icon: Icon(Icons.event_outlined),
              selectedIcon: Icon(Icons.event),
              label: 'Eventos',
            ),
            NavigationDestination(
              icon: Icon(Icons.route_outlined),
              selectedIcon: Icon(Icons.route),
              label: 'Roteiro',
            ),
            NavigationDestination(
              icon: Icon(Icons.luggage_outlined),
              selectedIcon: Icon(Icons.luggage),
              label: 'Viagens',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Perfil',
            ),
          ],
        ),
      ),
    );
  }
}
