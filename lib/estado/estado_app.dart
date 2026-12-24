import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../dados/acervo.dart';
import '../dados/conteudo.dart';
import '../dados/palavra.dart';
import '../servicos/notificacoes.dart';

/// Abas de C1, na ordem da tela.
enum Aba { hoje, lexico, categorias, favoritos }

/// Tudo o que muda no app. Fica guardado só no aparelho.
class EstadoApp extends ChangeNotifier {
  EstadoApp({
    required this.conteudo,
    required SharedPreferences preferencias,
    this.notificacoes = const SemNotificacoes(),
    this.relogio = DateTime.now,
  }) : _prefs = preferencias,
       _acervo = Acervo(conteudo, relogio()) {
    _favoritas = [
      for (final id in _prefs.getStringList(_chaveFavoritas) ?? <String>[])
        ?int.tryParse(id),
    ];
    _modoTema =
        ThemeMode.values.asNameMap()[_prefs.getString(_chaveTema)] ??
        ThemeMode.system;
    _boasVindasVistas = _prefs.getBool(_chaveBoasVindas) ?? false;
    _notificacaoLigada = _prefs.getBool(_chaveNotificacao) ?? false;
  }

  static const _chaveFavoritas = 'favoritas';
  static const _chaveTema = 'tema';
  static const _chaveBoasVindas = 'boasVindasVistas';
  static const _chaveRevelada = 'reveladaEm';
  static const _chaveNotificacao = 'notificacaoLigada';

  final Conteudo conteudo;
  final Notificacoes notificacoes;
  final DateTime Function() relogio;
  final SharedPreferences _prefs;

  // Palavras liberadas

  Acervo _acervo;
  Acervo get acervo => _acervo;

  /// Chamado à meia-noite e quando o app volta ao primeiro plano.
  void atualizarDia() {
    final novo = Acervo(conteudo, relogio());
    if (novo.hoje == _acervo.hoje) return;
    _acervo = novo;
    notifyListeners();
  }

  /// Se a palavra de hoje ainda não se revelou em T2 (seção 3.7 da bíblia).
  bool get faltaRevelar => _prefs.getString(_chaveRevelada) != _dia;

  /// Não avisa ninguém: a animação já está na tela.
  void marcarRevelada() => _prefs.setString(_chaveRevelada, _dia);

  String get _dia => _acervo.hoje.toIso8601String().substring(0, 10);

  // Abas

  Aba _aba = Aba.hoje;
  Aba get aba => _aba;

  void irPara(Aba aba) {
    if (_aba == aba) return;
    _aba = aba;
    notifyListeners();
  }

  // Favoritos

  /// Ids, da favoritada mais recente para a mais antiga.
  late final List<int> _favoritas;

  List<Palavra> get favoritas {
    final porId = {for (final p in acervo.liberadas) p.id: p};
    return [for (final id in _favoritas) ?porId[id]];
  }

  bool ehFavorita(Palavra palavra) => _favoritas.contains(palavra.id);

  void alternarFavorita(Palavra palavra) {
    if (!_favoritas.remove(palavra.id)) _favoritas.insert(0, palavra.id);
    _prefs.setStringList(_chaveFavoritas, [for (final id in _favoritas) '$id']);
    notifyListeners();
  }

  // Ajustes

  late ThemeMode _modoTema;
  ThemeMode get modoTema => _modoTema;

  void definirTema(ThemeMode modo) {
    _modoTema = modo;
    _prefs.setString(_chaveTema, modo.name);
    notifyListeners();
  }

  late bool _boasVindasVistas;
  bool get boasVindasVistas => _boasVindasVistas;

  void concluirBoasVindas() {
    _boasVindasVistas = true;
    _prefs.setBool(_chaveBoasVindas, true);
    notifyListeners();
  }

  late bool _notificacaoLigada;
  bool get notificacaoLigada => _notificacaoLigada;

  bool _notificacaoBloqueada = false;

  /// A pessoa tentou ligar, mas o celular não permitiu.
  bool get notificacaoBloqueada => _notificacaoBloqueada;

  Future<void> definirNotificacao(bool ligar) async {
    if (!ligar) _guardarNotificacao(ligada: false, bloqueada: false);
    try {
      if (ligar) {
        final permitiu = await notificacoes.ligar(acervo);
        _guardarNotificacao(ligada: permitiu, bloqueada: !permitiu);
      } else {
        await notificacoes.desligar();
      }
    } catch (erro) {
      // Falhou por outro motivo: a chave fica desligada, sem culpar a permissão.
      debugPrint('Notificação não alterada: $erro');
      _guardarNotificacao(ligada: false, bloqueada: false);
    }
  }

  /// Renova os avisos dos próximos dias; ver [Notificacoes.reprogramar].
  Future<void> renovarNotificacoes() async {
    if (!_notificacaoLigada) return _conferirBloqueio();
    final permitida = await notificacoes.reprogramar(acervo);
    // A pessoa pode ter desligado a chave durante a espera.
    if (!permitida && _notificacaoLigada) {
      _guardarNotificacao(ligada: false, bloqueada: true);
    }
  }

  /// Se a pessoa liberou os avisos nos ajustes do celular, o texto de bloqueio
  /// deixa de valer. A chave continua desligada até ela a ligar.
  Future<void> _conferirBloqueio() async {
    if (!_notificacaoBloqueada || !await notificacoes.permitida()) return;
    _notificacaoBloqueada = false;
    notifyListeners();
  }

  void _guardarNotificacao({required bool ligada, required bool bloqueada}) {
    _notificacaoLigada = ligada;
    _notificacaoBloqueada = bloqueada;
    _prefs.setBool(_chaveNotificacao, ligada);
    notifyListeners();
  }
}

/// Dá acesso ao [EstadoApp] e reconstrói quem o lê quando ele muda.
class Escopo extends InheritedNotifier<EstadoApp> {
  const Escopo({super.key, required EstadoApp estado, required super.child})
    : super(notifier: estado);

  static EstadoApp de(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Escopo>()!.notifier!;
}
