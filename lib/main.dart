import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/servicos.dart';
import 'core/tema.dart';
import 'screens/app_shell.dart';
import 'services/api_client.dart';
import 'services/auth_service.dart';
import 'services/eventos_controller.dart';
import 'services/eventos_repository.dart';
import 'services/favoritos_service.dart';
import 'services/localizacao_service.dart';
import 'services/provedor_geolocator.dart';
import 'services/tema_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final api = ApiClient();

  final auth = AuthService(prefs: prefs, api: api);
  await auth.carregarSessao();

  final eventos = EventosController(EventosRepository(api), prefs);
  unawaited(eventos.carregar());

  final localizacao = LocalizacaoService(const ProvedorGeolocator());
  unawaited(localizacao.iniciar());

  runApp(
    ExploraApp(
      auth: auth,
      favoritos: FavoritosService(prefs),
      eventos: eventos,
      tema: TemaService(prefs),
      localizacao: localizacao,
    ),
  );
}

class ExploraApp extends StatelessWidget {
  const ExploraApp({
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
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: tema,
      builder: (context, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Explora+',
        theme: ExploraTema.claro(),
        darkTheme: ExploraTema.escuro(),
        themeMode: tema.modo,
        locale: const Locale('pt', 'BR'),
        supportedLocales: const [Locale('pt', 'BR')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => ServicosApp(
          eventos: eventos,
          localizacao: localizacao,
          child: child ?? const SizedBox.shrink(),
        ),
        home: AppShell(
          auth: auth,
          favoritos: favoritos,
          eventos: eventos,
          tema: tema,
          localizacao: localizacao,
        ),
      ),
    );
  }
}
