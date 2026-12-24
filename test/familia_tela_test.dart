import 'package:etymon/componentes/icone.dart';
import 'package:etymon/componentes/linha_palavra.dart';
import 'package:etymon/dados/acervo.dart';
import 'package:etymon/dados/palavra.dart';
import 'package:etymon/telas/detalhe_tela.dart';
import 'package:etymon/telas/familia_tela.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoio.dart';

Palavra _palavra(String nome) =>
    conteudo.palavras.firstWhere((p) => p.palavra == nome);

final _acervo = Acervo(conteudo, estreia);

FamiliaTela _tela(String nome) {
  final p = _palavra(nome);
  return FamiliaTela(familia: _acervo.familiaDe(p)!, origem: p);
}

Finder _naFamilia(Finder alvo) =>
    find.descendant(of: find.byType(FamiliaTela), matching: alvo);

void main() {
  setUpAll(carregarFontes);

  group('relacionadas', () {
    testWidgets('a liberada abre T5; a outra é só texto', (tester) async {
      await abrirApp(tester, tela: DetalheTela(palavra: _palavra('euforia')));
      final linhas = tester.widgetList<LinhaPalavra>(find.byType(LinhaPalavra));
      expect(
        [for (final l in linhas) l.palavra.palavra],
        ['metáfora', 'semáforo'],
      );
      expect(find.text('disforia'), findsOneWidget);

      await tester.ensureVisible(find.text('metáfora'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('metáfora'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<DetalheTela>(find.byType(DetalheTela)).palavra.palavra,
        'metáfora',
      );
    });

    testWidgets('a futura não se distingue da que não existe', (tester) async {
      final sal = _palavra('sal');
      expect(sal.relacionadas, containsAll(['salada', 'salmoura']));
      await abrirApp(tester, tela: DetalheTela(palavra: sal));
      expect(find.byType(LinhaPalavra), findsNothing);
      final textos = [
        for (final nome in ['salada', 'salmoura'])
          tester.widget<Text>(find.text(nome)).style,
      ];
      expect(textos.first, textos.last);
    });

    testWidgets('depois de liberada, a mesma palavra vira toque', (
      tester,
    ) async {
      await abrirApp(
        tester,
        estado: await criarEstado(relogio: () => DateTime(2027, 12, 24)),
        tela: DetalheTela(palavra: _palavra('sal')),
      );
      expect(find.widgetWithText(LinhaPalavra, 'salada'), findsOneWidget);
    });

    testWidgets('sem família, não há link', (tester) async {
      await abrirApp(tester, tela: DetalheTela(palavra: _palavra('sal')));
      expect(find.textContaining('Ver a família'), findsNothing);
    });

    testWidgets('"Ver a família" abre T9', (tester) async {
      await abrirApp(tester, tela: DetalheTela(palavra: _palavra('euforia')));
      final link = find.text('Ver a família de phérein');
      await tester.ensureVisible(link);
      await tester.pumpAndSettle();
      await tester.tap(link);
      await tester.pumpAndSettle();
      expect(_naFamilia(find.text('phérein')), findsOneWidget);
    });
  });

  test('cada família tem duas ou mais liberadas na estreia', () {
    expect(conteudo.familias, hasLength(3));
    for (final f in conteudo.familias) {
      final liberadas = f.palavras.where((n) => _acervo.liberada(n) != null);
      expect(liberadas.length, greaterThan(1), reason: f.raiz);
      expect(f.palavras.toSet(), hasLength(f.palavras.length));
    }
  });

  testWidgets('mostra raiz, sentido, liberadas e citadas, na ordem', (
    tester,
  ) async {
    await abrirApp(tester, tela: _tela('euforia'));
    final topos = [
      for (final t in [
        'Família',
        'phérein',
        "do grego, 'levar, suportar'",
        'euforia',
        'metáfora',
        'semáforo',
        'disforia',
        'periferia',
      ])
        tester.getTopLeft(_naFamilia(find.text(t))).dy,
    ];
    expect(topos, [...topos]..sort());
    // Só a palavra de onde a pessoa veio leva o interponto.
    expect(_naFamilia(find.byType(Interponto)), findsOneWidget);
    // As três liberadas e o botão de voltar.
    expect(_naFamilia(find.byType(InkWell)), findsNWidgets(4));
  });

  testWidgets('a palavra de origem volta, e a outra abre T5', (tester) async {
    await abrirApp(tester, tela: _tela('fado'));
    await tester.tap(_naFamilia(find.text('fada')));
    await tester.pumpAndSettle();
    expect(find.byType(DetalheTela), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(_naFamilia(find.text('fado')));
    await tester.pumpAndSettle();
    expect(find.byType(FamiliaTela), findsNothing);
    expect(find.byType(DetalheTela), findsNothing);
  });

  testWidgets('com movimento reduzido, os sulcos já estão prontos', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    await abrirApp(tester);
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .push(
          PageRouteBuilder<void>(
            transitionDuration: Duration.zero,
            pageBuilder: (_, _, _) => _tela('fado'),
          ),
        );
    await tester.pump();
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
  });

  for (final nome in ['euforia', 'oportunidade', 'fado']) {
    testWidgets('$nome cabe em 320 × 568 a 200%', (tester) async {
      await abrirApp(
        tester,
        tela: _tela(nome),
        tamanho: const Size(320, 568),
        escalaTexto: 2,
      );
      expect(tester.takeException(), isNull);
      for (final t in _naFamilia(find.byType(Text)).evaluate()) {
        final area = tester.getRect(find.byWidget(t.widget));
        expect(area.right, lessThanOrEqualTo(320), reason: '${t.widget}');
      }
      final ultima = _acervo.familiaDe(_palavra(nome))!.palavras.last;
      await tester.ensureVisible(_naFamilia(find.text(ultima)));
      await tester.pumpAndSettle();
      expect(_naFamilia(find.text(ultima)).hitTestable(), findsOneWidget);
    });
  }

  testWidgets('leitor de tela: botões com nome e 48 de altura', (tester) async {
    final leitor = tester.ensureSemantics();
    await abrirApp(tester, tela: _tela('fado'));
    expect(
      tester.getSemantics(_naFamilia(find.text('fada'))),
      isSemantics(isButton: true, hasTapAction: true),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    leitor.dispose();
  });
}
