import 'package:etymon/componentes/pagina_palavra.dart';
import 'package:etymon/telas/ajustes_tela.dart';
import 'package:etymon/telas/hoje_tela.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoio.dart';

Finder _naTela(Finder alvo) =>
    find.descendant(of: find.byType(HojeTela), matching: alvo);

double _rolado(WidgetTester tester) => tester
    .state<ScrollableState>(_naTela(find.byType(Scrollable)).first)
    .position
    .pixels;

void main() {
  setUpAll(carregarFontes);

  testWidgets('mostra a data e a palavra do dia', (tester) async {
    await abrirApp(tester);
    expect(_naTela(find.text('Quinta-feira, 24 de dezembro')), findsOneWidget);
    expect(_naTela(find.text('saudade')), findsOneWidget);
    expect(_naTela(find.text('XXXI')), findsOneWidget);
    expect(_naTela(find.byTooltip('Voltar')), findsNothing);
  });

  testWidgets('palavra, resumo e significado cabem na primeira dobra', (
    tester,
  ) async {
    tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
    await abrirApp(tester);
    final significado = _naTela(
      find.text('Sentimento de falta de alguém, de um lugar ou de um tempo.'),
    );
    final base = tester.getRect(find.byType(HojeTela)).bottom;
    expect(tester.getRect(significado).bottom, lessThanOrEqualTo(base));
  });

  testWidgets('C2 tem 48 × 48 e abre os ajustes', (tester) async {
    await abrirApp(tester);
    final ajustes = _naTela(find.byTooltip('Ajustes'));
    expect(tester.getSize(ajustes).shortestSide, greaterThanOrEqualTo(48));
    await tester.tap(ajustes);
    await tester.pumpAndSettle();
    expect(find.byType(AjustesTela), findsOneWidget);
  });

  testWidgets('à meia-noite troca a palavra e volta ao topo', (tester) async {
    var agora = estreia;
    final estado = await criarEstado(relogio: () => agora);
    await abrirApp(tester, estado: estado);
    await tester.drag(find.byType(PaginaPalavra), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(_rolado(tester), greaterThan(0));

    estado.alternarFavorita(estado.acervo.palavraDoDia);
    await tester.pumpAndSettle();
    expect(_rolado(tester), greaterThan(0));

    agora = DateTime(2026, 12, 25);
    estado.atualizarDia();
    await tester.pumpAndSettle();
    expect(_rolado(tester), 0);
    expect(_naTela(find.text('Sexta-feira, 25 de dezembro')), findsOneWidget);
    expect(
      _naTela(find.text(estado.acervo.palavraDoDia.palavra)),
      findsOneWidget,
    );
    expect(_naTela(find.text('saudade')), findsNothing);
    expect(_naTela(find.text('Favoritar')), findsOneWidget);
  });

  testWidgets('texto a 200% em tela pequena', (tester) async {
    await abrirApp(tester, tamanho: const Size(320, 568), escalaTexto: 2);
    expect(tester.takeException(), isNull);
    final data = tester.getRect(
      _naTela(find.text('Quinta-feira, 24 de dezembro')),
    );
    final ajustes = tester.getRect(_naTela(find.byTooltip('Ajustes')));
    expect(data.right, lessThanOrEqualTo(ajustes.left));
    expect(ajustes.right, lessThanOrEqualTo(320));
  });
}
