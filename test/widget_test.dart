import 'dart:convert';

import 'package:explora_app/data.dart';
import 'package:explora_app/main.dart';
import 'package:explora_app/screens/explorar.dart';
import 'package:explora_app/screens/planejar_roteiro.dart';
import 'package:explora_app/screens/roteiro.dart';
import 'package:explora_app/screens/home_screen.dart';
import 'package:explora_app/services/api_client.dart';
import 'package:explora_app/services/auth_service.dart';
import 'package:explora_app/services/eventos_controller.dart';
import 'package:explora_app/services/eventos_repository.dart';
import 'package:explora_app/services/favoritos_service.dart';
import 'package:explora_app/services/localizacao_service.dart';
import 'package:explora_app/services/tema_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _ProvedorFalso implements ProvedorLocalizacao {
  _ProvedorFalso({this.permissaoAtual = PermissaoLocal.concedida});

  PermissaoLocal permissaoAtual;

  @override
  Future<bool> servicoAtivo() async => true;

  @override
  Future<PermissaoLocal> permissao() async => permissaoAtual;

  @override
  Future<PermissaoLocal> pedirPermissao() async {
    permissaoAtual = PermissaoLocal.concedida;
    return permissaoAtual;
  }

  @override
  Future<PosicaoLocal> posicaoAtual() async =>
      const PosicaoLocal(-23.5874, -46.6576);

  @override
  Future<void> abrirConfiguracoesApp() async {}

  @override
  Future<void> abrirConfiguracoesLocalizacao() async {}
}

Future<(ExploraApp, SharedPreferences, EventosController)> _montarApp([
  Map<String, Object> salvos = const {},
  ProvedorLocalizacao? provedor,
]) async {
  SharedPreferences.setMockInitialValues(salvos);
  final prefs = await SharedPreferences.getInstance();
  final api = ApiClient(
    client: MockClient((_) async => http.Response('erro', 500)),
  );
  final eventos = EventosController(EventosRepository(api), prefs);
  eventos.carregar();
  final nominatim = MockClient(
    (_) async => http.Response.bytes(
      utf8.encode(
        jsonEncode({
          'address': {'city': 'São Paulo', 'ISO3166-2-lvl4': 'BR-SP'},
        }),
      ),
      200,
    ),
  );
  final localizacao = LocalizacaoService(
    provedor ?? _ProvedorFalso(),
    cliente: nominatim,
  );
  localizacao.iniciar();
  final app = ExploraApp(
    auth: AuthService(prefs: prefs, api: api),
    favoritos: FavoritosService(prefs),
    eventos: eventos,
    tema: TemaService(prefs),
    localizacao: localizacao,
  );
  return (app, prefs, eventos);
}

Future<void> _irParaAba(WidgetTester tester, String rotulo) async {
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text(rotulo),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _rolarExplorarAte(WidgetTester tester, Finder alvo) async {
  final rolagem = find
      .descendant(
        of: find.byType(ExplorarScreen),
        matching: find.byType(Scrollable),
      )
      .first;
  await tester.dragUntilVisible(alvo, rolagem, const Offset(0, -200));
  await tester.pumpAndSettle();
}

void _reiniciarRoteiros() {
  final exemplo = Plano(
    destino: 'Rio de Janeiro, RJ',
    inicio: DateTime(2024, 6, 3),
    fim: DateTime(2024, 6, 7),
    orcamento: 4500,
    viajantes: 2,
  );
  roteiros.value = [exemplo];
  plano.value = exemplo;
  roteiroIniciado.value = false;
}

void main() {
  setUp(_reiniciarRoteiros);

  testWidgets('Abre no Explorar com a barra de navegação', (tester) async {
    final (app, _, _) = await _montarApp();
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('EXPLORA+'), findsOneWidget);
  });

  testWidgets('Aba Eventos mostra a demonstração quando a API falha', (
    tester,
  ) async {
    final (app, _, _) = await _montarApp();
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    await _irParaAba(tester, 'Eventos');

    expect(find.text('Festival de Música'), findsWidgets);
    expect(
      find.text('Servidor indisponível. Exibindo eventos de demonstração.'),
      findsOneWidget,
    );
  });

  testWidgets('Favoritar um evento salva o ID no aparelho', (tester) async {
    final (app, prefs, _) = await _montarApp();
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    await _irParaAba(tester, 'Eventos');

    final coracao = find
        .descendant(
          of: find.byType(HomeScreen),
          matching: find.byIcon(Icons.favorite_border),
        )
        .last;
    await tester.ensureVisible(coracao);
    await tester.pumpAndSettle();
    await tester.tap(coracao);
    await tester.pumpAndSettle();

    expect(prefs.getStringList('favoritos_ids'), isNotEmpty);
  });

  testWidgets('Perfil mostra o visitante e o botão de entrar', (tester) async {
    final (app, _, _) = await _montarApp();
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    await _irParaAba(tester, 'Perfil');

    expect(find.text('Visitante'), findsOneWidget);
    expect(find.text('Entrar'), findsWidgets);
  });

  testWidgets('Trocar o tema no Perfil muda o modo e salva a escolha', (
    tester,
  ) async {
    final (app, prefs, _) = await _montarApp();
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    ThemeMode modo() =>
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode!;
    expect(modo(), ThemeMode.system);

    await _irParaAba(tester, 'Perfil');
    await tester.tap(find.text('Config.'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Escuro'));
    await tester.pumpAndSettle();
    expect(modo(), ThemeMode.dark);
    expect(prefs.getString('tema_modo'), 'escuro');

    await tester.tap(find.text('Claro'));
    await tester.pumpAndSettle();
    expect(modo(), ThemeMode.light);

    await tester.tap(find.text('Automático'));
    await tester.pumpAndSettle();
    expect(modo(), ThemeMode.system);
    expect(prefs.getString('tema_modo'), 'automatico');
  });

  testWidgets('Restaura o tema escuro salvo ao abrir o app', (tester) async {
    final (app, _, _) = await _montarApp({'tema_modo': 'escuro'});
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    final modo =
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode;
    expect(modo, ThemeMode.dark);
  });

  testWidgets('Exclui um roteiro criado no planejador e permite desfazer', (
    tester,
  ) async {
    final (app, _, _) = await _montarApp();
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    await _irParaAba(tester, 'Viagens');

    await tester.tap(find.text('Planejar nova viagem'));
    await tester.pumpAndSettle();

    final lista = find.descendant(
      of: find.byType(PlanejarRoteiroScreen),
      matching: find.byType(ListView),
    );
    final lixeira = find.byIcon(Icons.delete_outline);
    await tester.dragUntilVisible(lixeira, lista, const Offset(0, -300));
    await tester.pumpAndSettle();

    await tester.tap(lixeira);
    await tester.pumpAndSettle();
    expect(find.text('Excluir roteiro?'), findsOneWidget);

    await tester.tap(find.text('Excluir'));
    await tester.pumpAndSettle();
    expect(roteiros.value, isEmpty);
    expect(plano.value, isNull);
    expect(find.text('Nada planejado ainda.'), findsOneWidget);

    await tester.tap(find.text('Desfazer'));
    await tester.pumpAndSettle();
    expect(roteiros.value, hasLength(1));
    expect(plano.value, isNotNull);
  });

  testWidgets('Sem roteiros, Explorar e Roteiro mostram o estado vazio', (
    tester,
  ) async {
    roteiros.value = [];
    plano.value = null;

    final (app, _, _) = await _montarApp();
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    expect(find.text('Nada planejado'), findsOneWidget);

    await _irParaAba(tester, 'Roteiro');
    final roteiro = find.byType(RoteiroScreen);
    expect(
      find.descendant(of: roteiro, matching: find.text('Nada planejado')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: roteiro, matching: find.text('Criar roteiro')),
      findsOneWidget,
    );
  });

  testWidgets('Explorar mostra a localização e os eventos mais próximos', (
    tester,
  ) async {
    final (app, _, _) = await _montarApp();
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    await _rolarExplorarAte(tester, find.text('Perto de você'));

    expect(find.text('Sua localização: São Paulo, SP'), findsOneWidget);
    expect(find.text('Festival de Música'), findsWidgets);
    expect(find.textContaining(' km'), findsWidgets);
    expect(find.text('Ver todos os eventos'), findsOneWidget);
  });

  testWidgets('Sem permissão, o botão Permitir ativa a localização', (
    tester,
  ) async {
    final provedor = _ProvedorFalso(permissaoAtual: PermissaoLocal.negada);
    final (app, _, _) = await _montarApp(const {}, provedor);
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    await _rolarExplorarAte(tester, find.text('Permitir'));
    expect(find.textContaining('Sua localização'), findsNothing);

    await tester.tap(find.text('Permitir'));
    await tester.pumpAndSettle();
    expect(find.text('Sua localização: São Paulo, SP'), findsOneWidget);
  });

  testWidgets('Cria um evento pelo formulário', (tester) async {
    final (app, _, controlador) = await _montarApp();
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    await _irParaAba(tester, 'Eventos');

    await tester.tap(find.byTooltip('Novo evento'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nome do evento'),
      'Feira de Artesanato',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Local (cidade ou endereço)'),
      'Campinas - SP',
    );
    await tester.tap(find.text('Escolher data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Criar evento'));
    await tester.pumpAndSettle();

    expect(controlador.eventos.first.nome, 'Feira de Artesanato');
    expect(find.text('Feira de Artesanato'), findsWidgets);
  });

  testWidgets('Edita um evento pelo menu do cartão', (tester) async {
    final (app, _, controlador) = await _montarApp();
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    await _irParaAba(tester, 'Eventos');

    await tester.tap(find.byTooltip('Mais opções').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Editar'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nome do evento'),
      'Festival Renomeado',
    );
    await tester.tap(find.text('Salvar alterações'));
    await tester.pumpAndSettle();

    expect(controlador.porId('demo-1')?.nome, 'Festival Renomeado');
    expect(find.text('Festival Renomeado'), findsWidgets);
  });

  testWidgets('Exclui um evento e permite desfazer', (tester) async {
    final (app, _, controlador) = await _montarApp();
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    await _irParaAba(tester, 'Eventos');

    await tester.tap(find.byTooltip('Mais opções').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir'));
    await tester.pumpAndSettle();
    expect(find.text('Excluir evento?'), findsOneWidget);

    await tester.tap(find.text('Excluir'));
    await tester.pumpAndSettle();
    expect(controlador.porId('demo-1'), isNull);

    await tester.tap(find.text('Desfazer'));
    await tester.pumpAndSettle();
    expect(controlador.porId('demo-1'), isNotNull);
  });

  testWidgets('Sem eventos, a aba Eventos mostra nada planejado', (
    tester,
  ) async {
    final (app, _, controlador) = await _montarApp();
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    for (final evento in List.of(controlador.eventos)) {
      await controlador.excluir(evento);
    }
    await _irParaAba(tester, 'Eventos');

    final home = find.byType(HomeScreen);
    expect(
      find.descendant(of: home, matching: find.text('Nada planejado por aqui')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: home, matching: find.text('Criar evento')),
      findsOneWidget,
    );
  });
}
