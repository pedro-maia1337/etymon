import 'package:etymon/componentes/item_lista.dart';
import 'package:etymon/design/cores.dart';
import 'package:etymon/telas/detalhe_tela.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoio.dart';

Future<void> _abrir(
  WidgetTester tester,
  int id, {
  String busca = '',
  Size tamanho = const Size(390, 844),
  double escalaTexto = 1,
}) => abrirApp(
  tester,
  tamanho: tamanho,
  escalaTexto: escalaTexto,
  tela: Scaffold(
    body: ListView(
      children: [
        ItemLista(
          palavra: conteudo.palavras.firstWhere((p) => p.id == id),
          busca: busca,
        ),
      ],
    ),
  ),
);

double _linhaDeBase(WidgetTester tester, String texto) {
  final caixa = tester.renderObject<RenderParagraph>(find.text(texto));
  return caixa.localToGlobal(Offset.zero).dy +
      caixa.getDryBaseline(caixa.constraints, TextBaseline.alphabetic)!;
}

void main() {
  setUpAll(carregarFontes);

  testWidgets('mede 89 e alinha a data à linha de base da palavra', (
    tester,
  ) async {
    await _abrir(tester, 29);
    expect(tester.getSize(find.byType(ItemLista)), const Size(390, 89));
    expect(tester.getTopLeft(find.text('fado')), const Offset(24, 16));
    expect(tester.getTopRight(find.text('22 de dezembro')).dx, 366);
    expect(
      _linhaDeBase(tester, '22 de dezembro'),
      moreOrLessEquals(_linhaDeBase(tester, 'fado'), epsilon: .1),
    );
  });

  testWidgets('o toque abre T5', (tester) async {
    await _abrir(tester, 29);
    await tester.tap(find.byType(ItemLista));
    await tester.pumpAndSettle();
    expect(
      tester.widget<DetalheTela>(find.byType(DetalheTela)).palavra.palavra,
      'fado',
    );
  });

  testWidgets('destaca o trecho encontrado em verde e sublinhado', (
    tester,
  ) async {
    await _abrir(tester, 27, busca: 'mago');
    final texto = tester.widget<Text>(find.text('mágoa')).textSpan! as TextSpan;
    final trecho = texto.children![1] as TextSpan;
    expect(trecho.text, 'mágo');
    expect(trecho.style!.color, Cores.claro.verde);
    expect(trecho.style!.decoration, TextDecoration.underline);
  });

  testWidgets('o leitor de tela lê um item só', (tester) async {
    final semantica = tester.ensureSemantics();
    await _abrir(tester, 29, busca: 'fa');
    final resumo = conteudo.palavras.firstWhere((p) => p.id == 29).resumo;
    expect(
      tester.getSemantics(find.byType(ItemLista)),
      isSemantics(
        label: 'fado\n22 de dezembro\n$resumo',
        isButton: true,
        hasTapAction: true,
      ),
    );
    semantica.dispose();
  });

  testWidgets('a palavra mais larga cabe em 320 com texto a 200%', (
    tester,
  ) async {
    await _abrir(tester, 80, tamanho: const Size(320, 568), escalaTexto: 2);
    expect(tester.takeException(), isNull);
    final palavra = tester.getRect(find.text('serendipidade'));
    expect(palavra.left, 24);
    expect(palavra.right, lessThanOrEqualTo(296.01));
    expect(
      tester.renderObject<RenderBox>(find.text('serendipidade')).size.height,
      64,
    );
  });
}
