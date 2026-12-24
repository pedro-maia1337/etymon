import 'dart:io';

import 'package:etymon/componentes/folha.dart';
import 'package:etymon/componentes/guia_widget.dart';
import 'package:etymon/dados/acervo.dart';
import 'package:etymon/design/cores.dart';
import 'package:etymon/navegacao.dart';
import 'package:etymon/servicos/notificacoes.dart';
import 'package:etymon/telas/ajustes_tela.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoio.dart';

class _Falsas extends SemNotificacoes {
  bool permite = true;
  bool falha = false;
  int ajustesAbertos = 0;

  @override
  Future<bool> ligar(Acervo acervo) async =>
      falha ? throw StateError('sem plugin') : permite;

  @override
  Future<bool> reprogramar(Acervo acervo) async => permite;

  @override
  Future<bool> permitida() async => permite;

  @override
  Future<void> abrirAjustesDoSistema() async => ajustesAbertos++;
}

const _bloqueio = 'As notificações estão bloqueadas nos ajustes do celular.';

void main() {
  setUpAll(carregarFontes);

  test('a versão mostrada é a do pubspec', () {
    final linha = File(
      'pubspec.yaml',
    ).readAsLinesSync().firstWhere((l) => l.startsWith('version:'));
    expect(linha.split(':').last.trim().split('+').first, versaoApp);
  });

  testWidgets('conteúdo na ordem da bíblia, sem horário', (tester) async {
    await abrirApp(tester, tela: const AjustesTela());
    final textos = tester
        .widgetList<Text>(
          find.descendant(
            of: find.byType(AjustesTela),
            matching: find.byType(Text),
          ),
        )
        .map((t) => t.data);
    expect(textos, [
      'Ajustes',
      'Aparência',
      'Sistema',
      'Notificação diária',
      'Widget',
      'Como adicionar o widget',
      'Sobre',
      'Versão',
      versaoApp,
      'Etimologias conferidas com o Wiktionary (CC BY-SA) e o '
          'Online Etymology Dictionary.',
    ]);
  });

  testWidgets('a aparência muda na hora, com a folha aberta', (tester) async {
    final estado = await abrirApp(tester, tela: const AjustesTela());
    await tester.tap(find.text('Aparência'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Escuro'));
    await tester.pumpAndSettle();

    expect(estado.modoTema, ThemeMode.dark);
    final folha = tester.widget<Material>(
      find
          .ancestor(of: find.text('Claro'), matching: find.byType(Material))
          .first,
    );
    expect(folha.color, Cores.escuro.superficie);
    expect(
      tester.getSemantics(find.text('Escuro').last),
      isSemantics(
        label: 'Escuro',
        isChecked: true,
        isInMutuallyExclusiveGroup: true,
        hasTapAction: true,
      ),
    );

    await tester.tapAt(const Offset(195, 60));
    await tester.pumpAndSettle();
    expect(find.text('Claro'), findsNothing);
    expect(find.text('Escuro'), findsOneWidget);
  });

  testWidgets('a chave liga e desliga, e é lida como interruptor', (
    tester,
  ) async {
    final estado = await abrirApp(tester, tela: const AjustesTela());
    final nome = find.text('Notificação diária');
    for (final ligada in [false, true, false]) {
      expect(estado.notificacaoLigada, ligada);
      expect(
        tester.getSemantics(nome),
        isSemantics(
          label: 'Notificação diária',
          hasToggledState: true,
          isToggled: ligada,
          hasTapAction: true,
        ),
      );
      await tester.tap(nome);
      await tester.pumpAndSettle();
    }
  });

  testWidgets('permissão negada: aviso, ajustes e nova tentativa', (
    tester,
  ) async {
    final falsas = _Falsas()..permite = false;
    final estado = await abrirApp(
      tester,
      estado: await criarEstado(notificacoes: falsas),
      tela: const AjustesTela(),
    );
    expect(find.text(_bloqueio), findsNothing);
    await tester.tap(find.text('Notificação diária'));
    await tester.pumpAndSettle();
    expect(estado.notificacaoLigada, isFalse);
    expect(find.text(_bloqueio), findsOneWidget);

    await tester.tap(find.text('Abrir ajustes'));
    expect(falsas.ajustesAbertos, 1);

    falsas.permite = true;
    await tester.tap(find.text('Notificação diária'));
    await tester.pumpAndSettle();
    expect(estado.notificacaoLigada, isTrue);
    expect(find.text(_bloqueio), findsNothing);
  });

  testWidgets('permissão dada nos ajustes do celular: o aviso some na volta', (
    tester,
  ) async {
    final falsas = _Falsas()..permite = false;
    final estado = await abrirApp(
      tester,
      estado: await criarEstado(notificacoes: falsas),
      tela: const AjustesTela(),
    );
    Future<void> irEVoltar() async {
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
    }

    await tester.tap(find.text('Notificação diária'));
    await tester.pumpAndSettle();
    await irEVoltar();
    expect(find.text(_bloqueio), findsOneWidget);

    falsas.permite = true;
    await irEVoltar();
    expect(find.text(_bloqueio), findsNothing);
    expect(estado.notificacaoLigada, isFalse);
  });

  testWidgets('permissão retirada depois: a chave volta para desligada', (
    tester,
  ) async {
    final falsas = _Falsas()..permite = false;
    final estado = await abrirApp(
      tester,
      estado: await criarEstado(
        guardado: {'boasVindasVistas': true, 'notificacaoLigada': true},
        notificacoes: falsas,
      ),
      tela: const AjustesTela(),
    );
    expect(estado.notificacaoLigada, isFalse);
    expect(find.text(_bloqueio), findsOneWidget);
  });

  test('falha do plugin não é tratada como bloqueio', () async {
    final estado = await criarEstado(notificacoes: _Falsas()..falha = true);
    await estado.definirNotificacao(true);
    expect(estado.notificacaoLigada, isFalse);
    expect(estado.notificacaoBloqueada, isFalse);
  });

  testWidgets('abre o guia do widget e volta', (tester) async {
    await abrirApp(tester, tela: const AjustesTela());
    await tester.tap(find.text('Como adicionar o widget'));
    await tester.pumpAndSettle();
    expect(find.text('Como adicionar o widget'), findsNWidgets(2));
    await tester.tapAt(const Offset(195, 60));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();
    expect(find.byType(AjustesTela), findsNothing);
  });

  testWidgets('cabe em 320 × 568 com texto a 200%', (tester) async {
    final falsas = _Falsas()..permite = false;
    await abrirApp(
      tester,
      estado: await criarEstado(notificacoes: falsas),
      tela: const AjustesTela(),
      tamanho: const Size(320, 568),
      escalaTexto: 2,
    );
    await tester.tap(find.text('Aparência'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Escuro'));
    await tester.tapAt(const Offset(160, 10));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Notificação diária'));
    await tester.tap(find.text('Notificação diária'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.textContaining('Etimologias'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester.getRect(find.textContaining('Etimologias')).bottom,
      lessThanOrEqualTo(568),
    );
  });

  testWidgets('o verde continua atrás da barra de status ao rolar', (
    tester,
  ) async {
    tester.view.padding = const FakeViewPadding(top: 24);
    await abrirApp(
      tester,
      tela: const AjustesTela(),
      tamanho: const Size(320, 568),
      escalaTexto: 2,
    );
    await tester.dragFrom(const Offset(160, 500), const Offset(0, -450));
    await tester.pumpAndSettle();
    expect(await corNoAlto(tester), Cores.claro.campo);
  });

  group('folha mais alta que a tela', () {
    Future<void> abrirAlta(WidgetTester tester) async {
      await abrirApp(
        tester,
        tela: const AjustesTela(),
        tamanho: const Size(320, 568),
        escalaTexto: 2,
      );
      mostrarFolha<void>(
        navegador.currentContext!,
        titulo: 'Alta',
        conteudo: (_) => const SizedBox(height: 2000),
      ).ignore();
      await tester.pumpAndSettle();
      expect(find.text('Alta'), findsOneWidget);
    }

    testWidgets('fecha com um toque no véu', (tester) async {
      await abrirAlta(tester);
      await tester.tapAt(const Offset(160, 28));
      await tester.pumpAndSettle();
      expect(find.text('Alta'), findsNothing);
    });

    testWidgets('fecha ao arrastar pela alça', (tester) async {
      await abrirAlta(tester);
      final topo = 568 * .1;
      // O fim da área de arraste, já sobre o título.
      await tester.dragFrom(Offset(160, topo + 46), const Offset(0, 400));
      await tester.pumpAndSettle();
      expect(find.text('Alta'), findsNothing);
    });

    testWidgets('o conteúdo rola', (tester) async {
      await abrirAlta(tester);
      final antes = tester.getTopLeft(find.text('Alta')).dy;
      await tester.dragFrom(const Offset(160, 400), const Offset(0, -200));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('Alta')).dy, lessThan(antes));
    });
  });

  testWidgets('alça e título da folha nas medidas aprovadas', (tester) async {
    await abrirApp(tester, tela: const AjustesTela());
    abrirGuiaWidget(navegador.currentContext!).ignore();
    await tester.pumpAndSettle();
    final titulo = tester.getRect(find.text('Como adicionar o widget').last);
    final folha = tester.getRect(
      find
          .ancestor(
            of: find.text('Como adicionar o widget').last,
            matching: find.byType(Material),
          )
          .first,
    );
    expect(titulo.top - folha.top, 40);
    expect(folha.bottom, 844);
  });
}
