import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/evento.dart';
import '../models/usuario.dart';
import '../services/auth_service.dart';
import '../services/eventos_controller.dart';
import '../services/favoritos_service.dart';
import '../services/tema_service.dart';
import '../theme.dart';
import '../widgets.dart';
import 'cadastro_screen.dart';
import 'detalhes_evento_screen.dart';
import 'login_screen.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({
    super.key,
    required this.auth,
    required this.favoritos,
    required this.eventos,
    required this.tema,
  });

  final AuthService auth;
  final FavoritosService favoritos;
  final EventosController eventos;
  final TemaService tema;

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  bool notificacoes = true, offline = false;

  String _iniciais(String nome) {
    final partes = nome.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (partes.isEmpty) return '?';
    if (partes.length == 1) return partes.first[0].toUpperCase();
    return (partes.first[0] + partes.last[0]).toUpperCase();
  }

  void _abrirLogin() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => LoginScreen(auth: widget.auth)),
    );
  }

  void _abrirCadastro() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => CadastroScreen(auth: widget.auth)),
    );
  }

  void _abrirDetalhes(Evento evento) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DetalhesEventoScreen(
          evento: evento,
          favoritos: widget.favoritos,
        ),
      ),
    );
  }

  Future<void> _restaurarEventos() async {
    final mensagens = ScaffoldMessenger.of(context);
    await widget.eventos.restaurarOriginais();
    mensagens
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Eventos originais restaurados.')),
      );
  }

  Future<void> _sair() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: const Text('Sair da conta?'),
        content: const Text('Você poderá entrar novamente quando quiser.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(contexto, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(contexto, true),
            child: const Text('Sair'),
          ),
        ],
      ),
    );
    if (confirmar != true) return;
    await widget.auth.sair();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Você saiu da sua conta.')));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.auth,
      builder: (context, _) {
        final usuario = widget.auth.usuario;

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light.copyWith(
            statusBarColor: Colors.transparent,
          ),
          child: DefaultTabController(
            length: 4,
            child: Column(children: [
              Container(
                color: kGreen,
                padding: EdgeInsets.only(
                  top: MediaQuery.paddingOf(context).top + 16,
                ),
                child: Column(children: [
                  CircleAvatar(
                    radius: 34,
                    backgroundColor: Colors.white24,
                    child: usuario == null
                        ? const Icon(Icons.person, color: Colors.white, size: 36)
                        : Text(
                            _iniciais(usuario.nome),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    usuario?.nome ?? 'Visitante',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    usuario?.email ?? 'Entre para salvar seus favoritos',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  if (usuario == null) ...[
                    const SizedBox(height: 10),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: kGreen,
                        minimumSize: const Size(0, 38),
                        padding: const EdgeInsets.symmetric(horizontal: 22),
                      ),
                      onPressed: _abrirLogin,
                      child: const Text('Entrar'),
                    ),
                  ],
                  const SizedBox(height: 8),
                  const TabBar(
                    isScrollable: true,
                    tabAlignment: TabAlignment.center,
                    labelColor: Colors.white,
                    unselectedLabelColor: Colors.white60,
                    indicatorColor: Colors.white,
                    dividerColor: Colors.transparent,
                    tabs: [
                      Tab(text: 'Dados'),
                      Tab(text: 'Favoritos'),
                      Tab(text: 'Histórico'),
                      Tab(text: 'Config.'),
                    ],
                  ),
                ]),
              ),
              Expanded(
                child: TabBarView(children: [
                  _abaDados(usuario),
                  _abaFavoritos(),
                  _lista([
                    _item(Icons.history, 'Rio de Janeiro, RJ', '15–18 Jun 2024'),
                    _item(Icons.history, 'Gramado, RS', '03–08 Jul 2023'),
                  ]),
                  _abaConfig(usuario != null),
                ]),
              ),
            ]),
          ),
        );
      },
    );
  }

  Widget _abaDados(Usuario? usuario) {
    if (usuario == null) {
      return ListView(children: [
        EstadoVazio(
          icone: Icons.lock_outline,
          titulo: 'Você ainda não entrou',
          mensagem: 'Entre ou crie uma conta para ver seus dados.',
          acao: Wrap(
            spacing: 10,
            children: [
              FilledButton(onPressed: _abrirLogin, child: const Text('Entrar')),
              OutlinedButton(
                onPressed: _abrirCadastro,
                child: const Text('Cadastre-se'),
              ),
            ],
          ),
        ),
      ]);
    }
    return _lista([
      _item(Icons.person_outline, 'Nome', usuario.nome),
      _item(Icons.email_outlined, 'E-mail', usuario.email),
    ]);
  }

  Widget _abaFavoritos() {
    return ListenableBuilder(
      listenable: Listenable.merge([widget.favoritos, widget.eventos]),
      builder: (context, _) {
        final favoritos = widget.eventos.eventos
            .where((e) => widget.favoritos.contem(e.id))
            .toList();

        if (favoritos.isEmpty) {
          return ListView(children: const [
            EstadoVazio(
              icone: Icons.favorite_border,
              titulo: 'Nenhum favorito ainda',
              mensagem: 'Toque no coração de um evento para salvá-lo aqui.',
            ),
          ]);
        }

        return _lista([
          for (final evento in favoritos)
            ListTile(
              onTap: () => _abrirDetalhes(evento),
              leading: Icon(evento.icone, color: kGreen),
              title: Text(
                evento.nome,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(evento.local),
              trailing: IconButton(
                tooltip: 'Remover dos favoritos',
                icon: const Icon(Icons.favorite, color: Colors.redAccent),
                onPressed: () => widget.favoritos.alternar(evento.id),
              ),
            ),
        ]);
      },
    );
  }

  Widget _seletorTema() {
    return ListenableBuilder(
      listenable: widget.tema,
      builder: (context, _) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Tema', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<ThemeMode>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: ThemeMode.light, label: Text('Claro')),
                  ButtonSegment(value: ThemeMode.dark, label: Text('Escuro')),
                  ButtonSegment(
                    value: ThemeMode.system,
                    label: Text('Automático'),
                  ),
                ],
                selected: {widget.tema.modo},
                onSelectionChanged: (escolha) =>
                    widget.tema.definir(escolha.first),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _abaConfig(bool logado) {
    return _lista([
      _seletorTema(),
      SwitchListTile(
        value: notificacoes,
        onChanged: (v) => setState(() => notificacoes = v),
        title: const Text('Notificações'),
      ),
      SwitchListTile(
        value: offline,
        onChanged: (v) => setState(() => offline = v),
        title: const Text('Mapas sem internet'),
      ),
      ListTile(
        leading: const Icon(Icons.restore_outlined, color: kGreen),
        title: const Text('Restaurar eventos originais'),
        subtitle: const Text('Desfaz edições e exclusões dos eventos originais'),
        onTap: _restaurarEventos,
      ),
      if (logado)
        ListTile(
          leading: const Icon(Icons.logout, color: Colors.red),
          title: const Text('Sair'),
          onTap: _sair,
        )
      else
        ListTile(
          leading: const Icon(Icons.login, color: kGreen),
          title: const Text('Entrar'),
          onTap: _abrirLogin,
        ),
    ]);
  }

  Widget _lista(List<Widget> children) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            decoration: cardBox(context, radius: 16),
            child: Column(children: children),
          ),
        ],
      );

  Widget _item(IconData i, String t, String s, {Color color = kGreen}) => ListTile(
        leading: Icon(i, color: color),
        title: Text(t, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(s),
      );
}
