import 'package:etymon/componentes/campo.dart';
import 'package:etymon/componentes/caneluras.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoio.dart';

/// Como no Android 14 em diante: quanto maior a letra, menos ela cresce.
class _EscalaAndroid extends TextScaler {
  const _EscalaAndroid();

  @override
  double scale(double fontSize) =>
      fontSize <= 20 ? fontSize * 2 : 40 + (fontSize - 20) * .9;

  @override
  double get textScaleFactor => 2;
}

void main() {
  setUpAll(carregarFontes);

  Future<void> abrirCampo(
    WidgetTester tester,
    Widget campo, {
    Size tamanho = const Size(390, 844),
    double escalaTexto = 1,
  }) {
    tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
    return abrirApp(
      tester,
      tamanho: tamanho,
      escalaTexto: escalaTexto,
      tela: Scaffold(
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [campo],
          ),
        ),
      ),
    );
  }

  for (final (nome, campo, altura, topoTitulo) in [
    ('abas', const CampoTitulo(titulo: 'Favoritos'), 192.0, 64.0),
    (
      'T3',
      const CampoTitulo(
        titulo: 'Léxico',
        abaixo: Padding(
          padding: EdgeInsets.only(top: 20),
          child: SizedBox(height: 52),
        ),
      ),
      264.0,
      64.0,
    ),
    ('T6', const CampoTitulo(titulo: 'Ajustes', comVoltar: true), 236.0, 103.0),
  ]) {
    testWidgets('CampoTitulo tem as medidas da referência: $nome', (
      tester,
    ) async {
      await abrirCampo(tester, campo);
      final area = tester.getRect(find.byType(CampoTitulo));
      expect(area, Rect.fromLTWH(0, 0, 390, altura));
      final titulo = tester.getRect(find.byType(TituloCampo));
      expect(titulo.topLeft, Offset(24, topoTitulo));
      expect(titulo.height, 80);
      final faixa = tester.getRect(
        find.descendant(
          of: find.byType(CampoTitulo),
          matching: find.byType(Caneluras),
        ),
      );
      expect(faixa, Rect.fromLTWH(0, altura - 24, 390, 24));
    });
  }

  for (final titulo in [
    'Favoritos',
    'Categorias',
    'Ideias e descobertas',
    'Outras línguas europeias',
  ]) {
    RenderParagraph paragrafo(WidgetTester tester) =>
        tester.renderObject(find.text(titulo));

    testWidgets('"$titulo" não parte palavras com texto a 200%', (
      tester,
    ) async {
      await abrirCampo(
        tester,
        CampoTitulo(titulo: titulo),
        tamanho: const Size(320, 568),
        escalaTexto: 2,
      );
      for (final palavra in RegExp(r'\S+').allMatches(titulo)) {
        final linhas = paragrafo(tester)
            .getBoxesForSelection(
              TextSelection(
                baseOffset: palavra.start,
                extentOffset: palavra.end,
              ),
            )
            .map((caixa) => caixa.top.round())
            .toSet();
        expect(linhas, hasLength(1), reason: palavra[0]);
      }
      // Diminui só o bastante: a palavra mais larga ocupa quase toda a linha.
      expect(
        paragrafo(tester).getMinIntrinsicWidth(double.infinity),
        inInclusiveRange(268, 272.01),
      );
    });

    testWidgets('"$titulo" não muda no tamanho normal', (tester) async {
      await abrirCampo(
        tester,
        TituloCampo(titulo, longo: titulo.contains(' ')),
      );
      expect(
        paragrafo(tester).text.style!.fontSize,
        titulo.contains(' ') ? 56 : 76,
      );
    });
  }

  testWidgets('título longo quebra entre palavras', (tester) async {
    await abrirCampo(
      tester,
      const TituloCampo('Outras línguas europeias', longo: true),
    );
    expect(tester.getSize(find.byType(TituloCampo)).height, 116);
  });

  testWidgets('não parte a palavra com a ampliação do Android', (tester) async {
    await abrirCampo(
      tester,
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const _EscalaAndroid()),
          child: const CampoTitulo(titulo: 'Categorias'),
        ),
      ),
      tamanho: const Size(320, 568),
    );
    final titulo = tester.renderObject<RenderParagraph>(
      find.text('Categorias'),
    );
    expect(
      titulo.getBoxesForSelection(
        const TextSelection(baseOffset: 0, extentOffset: 10),
      ),
      hasLength(1),
    );
  });

  testWidgets('voltar tem 48 × 48, rótulo e fecha a tela', (tester) async {
    final semantica = tester.ensureSemantics();
    await abrirCampo(tester, const BarraVoltar());
    final botao = find.byType(IconButton).hitTestable();
    expect(tester.getRect(botao), const Rect.fromLTWH(12, 0, 48, 48));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Voltar')),
      isSemantics(
        label: 'Voltar',
        tooltip: 'Voltar',
        isButton: true,
        hasTapAction: true,
      ),
    );
    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();
    expect(find.byType(BarraVoltar), findsNothing);
    semantica.dispose();
  });

  testWidgets('data ocupa mais de uma linha com texto a 200%', (tester) async {
    const data = 'Quarta-feira, 30 de dezembro';
    await abrirCampo(
      tester,
      const BarraVoltar(texto: data),
      tamanho: const Size(320, 568),
      escalaTexto: 2,
    );
    final texto = tester.getRect(find.text(data));
    final barra = tester.getRect(find.byType(BarraVoltar));
    expect(texto.height, greaterThanOrEqualTo(80));
    expect(texto.right, lessThanOrEqualTo(296));
    expect(barra.height, greaterThanOrEqualTo(texto.height));
  });
}
