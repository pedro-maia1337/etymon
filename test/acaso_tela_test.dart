import 'dart:math';

import 'package:etymon/componentes/caneluras.dart';
import 'package:etymon/componentes/pagina_palavra.dart';
import 'package:etymon/dados/acervo.dart';
import 'package:etymon/dados/palavra.dart';
import 'package:etymon/estado/estado_app.dart';
import 'package:etymon/telas/acaso_tela.dart';
import 'package:etymon/telas/lexico_tela.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoio.dart';

Finder _na(Finder alvo) =>
    find.descendant(of: find.byType(AcasoTela), matching: alvo);

PaginaPalavra _pagina(WidgetTester tester) =>
    tester.widget(_na(find.byType(PaginaPalavra)));

Palavra _palavra(WidgetTester tester) => _pagina(tester).palavra;

Inscricao _letra(WidgetTester tester) =>
    tester.widget<Caneluras>(_na(find.byType(Caneluras))).inscricao!.value;

void main() {
  setUpAll(carregarFontes);
  final liberadas = {for (final p in Acervo(conteudo, estreia).liberadas) p.id};

  testWidgets('o livro do Léxico abre uma palavra, e voltar leva a ele', (
    tester,
  ) async {
    final estado = await criarEstado();
    estado.irPara(Aba.lexico);
    await abrirApp(tester, estado: estado);
    final livro = find.byTooltip('Abrir ao acaso');
    expect(tester.getSize(livro), const Size(52, 52));
    await tester.tap(livro);
    await tester.pumpAndSettle();
    expect(_na(find.text('Ao acaso')), findsOneWidget);
    expect(liberadas, contains(_palavra(tester).id));
    await tester.tap(_na(find.byTooltip('Voltar')));
    await tester.pumpAndSettle();
    expect(find.byType(LexicoTela).hitTestable(), findsOneWidget);
  });

  testWidgets('"Outra" troca a palavra, só por liberadas, e volta ao topo', (
    tester,
  ) async {
    await abrirApp(tester, tela: AcasoTela(sorte: Random(7)));
    final rolagem = _na(find.byType(Scrollable)).first;
    for (var i = 0; i < 40; i++) {
      final antes = _palavra(tester).id;
      tester.state<ScrollableState>(rolagem).position.jumpTo(200);
      await tester.pump();
      await tester.tap(_na(find.text('Outra')));
      await tester.pumpAndSettle();
      final depois = _palavra(tester).id;
      expect(depois, isNot(antes));
      expect(liberadas, contains(depois));
      expect(tester.state<ScrollableState>(rolagem).position.pixels, 0);
    }
  });

  testWidgets('três letras passam e a da palavra fica', (tester) async {
    await abrirApp(tester, tela: AcasoTela(sorte: Random(3)));
    await tester.tap(_na(find.text('Outra')));
    await tester.pump();
    final vistas = <String>[];
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 112));
      vistas.add(_letra(tester).letra!);
      await tester.pump(const Duration(milliseconds: 113));
    }
    expect(vistas.toSet(), hasLength(4));
    expect(vistas.last, inicialInscrita(_palavra(tester).palavra));
    await tester.pumpAndSettle();
    expect(_letra(tester).engrossado(0), 1);
    expect(
      tester
          .widget<FadeTransition>(
            find
                .ancestor(
                  of: _na(find.text(_palavra(tester).classe)),
                  matching: find.byType(FadeTransition),
                )
                .first,
          )
          .opacity
          .value,
      1,
    );
  });

  testWidgets('com movimento reduzido, a palavra já aparece', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    await abrirApp(tester, tela: AcasoTela(sorte: Random(3)));
    await tester.tap(_na(find.text('Outra')));
    await tester.pump();
    expect(_letra(tester).engrossado(0), 1);
    expect(_letra(tester).letra, inicialInscrita(_palavra(tester).palavra));
  });

  testWidgets('"Outra" fica na altura de C5, sem encostar', (tester) async {
    await abrirApp(tester, tela: AcasoTela(sorte: Random(3)));
    await tester.tap(_na(find.text('Favoritar')));
    await tester.pumpAndSettle();
    final acoes = tester.getRect(_na(find.byType(AcoesPalavra)));
    final outra = tester.getRect(
      find
          .ancestor(
            of: _na(find.text('Outra')),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(outra.left, 24);
    expect(outra.top, acoes.top);
    expect(outra.height, 52);
    expect(acoes.left - outra.right, greaterThanOrEqualTo(12));
  });

  testWidgets('em 320 × 568 a 200%, "Outra" vai para o alto', (tester) async {
    await abrirApp(
      tester,
      tela: AcasoTela(sorte: Random(3)),
      tamanho: const Size(320, 568),
      escalaTexto: 2,
    );
    expect(tester.takeException(), isNull);
    expect(_na(find.text('Outra')), findsNothing);
    final antes = _palavra(tester);
    final outra = _na(find.byTooltip('Outra'));
    expect(tester.getSize(outra), const Size(48, 48));
    await tester.tap(outra);
    await tester.pumpAndSettle();
    expect(_palavra(tester), isNot(antes));
    expect(tester.takeException(), isNull);
  });

  testWidgets('leitor de tela: nomes e toques de 48', (tester) async {
    final leitor = tester.ensureSemantics();
    await abrirApp(tester, tela: AcasoTela(sorte: Random(3)));
    expect(
      tester.getSemantics(_na(find.text('Outra'))),
      isSemantics(label: 'Outra', isButton: true, hasTapAction: true),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    leitor.dispose();
  });
}
