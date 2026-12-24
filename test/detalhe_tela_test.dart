import 'package:etymon/componentes/campo.dart';
import 'package:etymon/componentes/navegacao_inferior.dart';
import 'package:etymon/componentes/pagina_palavra.dart';
import 'package:etymon/dados/palavra.dart';
import 'package:etymon/telas/categoria_tela.dart';
import 'package:etymon/telas/detalhe_tela.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoio.dart';

void main() {
  setUpAll(carregarFontes);

  Palavra palavra(int id) => conteudo.palavras.firstWhere((p) => p.id == id);
  final fado = palavra(29);

  Finder naTela(Finder alvo) =>
      find.descendant(of: find.byType(DetalheTela), matching: alvo);

  testWidgets('mostra a data e o conteúdo de fado, sem C1 nem C2', (
    tester,
  ) async {
    tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
    await abrirApp(tester, tela: DetalheTela(palavra: fado));
    for (final texto in [
      'Quarta-feira, 30 de dezembro',
      'XXIX',
      'fado',
      fado.classe,
      fado.resumo,
      fado.significado,
      'fatum',
      fado.historia,
      'Relacionadas',
      ...fado.relacionadas,
      'Deuses e assombros',
      'Latim',
    ]) {
      expect(naTela(find.text(texto)), findsOneWidget, reason: texto);
    }
    expect(naTela(find.byType(NavegacaoInferior)), findsNothing);
    expect(naTela(find.byTooltip('Ajustes')), findsNothing);
    expect(tester.getSize(naTela(find.byType(Campo))).height, 552);
  });

  testWidgets('oculta o étimo nulo', (tester) async {
    final abacaxi = palavra(141);
    expect(abacaxi.etimo, isNull);
    await abrirApp(
      tester,
      estado: await criarEstado(relogio: () => DateTime(2027, 6)),
      tela: DetalheTela(palavra: abacaxi),
    );
    // Resumo, significado, história, relacionadas e categorias.
    final corpo = tester.widget<Column>(
      find
          .ancestor(
            of: find.text(abacaxi.historia),
            matching: find.byType(Column),
          )
          .first,
    );
    expect(corpo.children, hasLength(5));
  });

  testWidgets('oculta a seção Relacionadas quando está vazia', (tester) async {
    final orangotango = palavra(30);
    expect(orangotango.relacionadas, isEmpty);
    await abrirApp(tester, tela: DetalheTela(palavra: orangotango));
    expect(naTela(find.text(orangotango.historia)), findsOneWidget);
    expect(naTela(find.text('Relacionadas')), findsNothing);
  });

  testWidgets('volta pelo botão', (tester) async {
    await abrirApp(tester, tela: DetalheTela(palavra: fado));
    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();
    expect(find.byType(DetalheTela), findsNothing);
  });

  testWidgets('volta pelo botão do sistema', (tester) async {
    await abrirApp(tester, tela: DetalheTela(palavra: fado));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(DetalheTela), findsNothing);
  });

  testWidgets(
    'volta pelo gesto do iOS',
    (tester) async {
      await abrirApp(tester, tela: DetalheTela(palavra: fado));
      await tester.dragFrom(const Offset(2, 400), const Offset(350, 0));
      await tester.pumpAndSettle();
      expect(find.byType(DetalheTela), findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets('favoritar guarda e retira a palavra', (tester) async {
    final estado = await abrirApp(tester, tela: DetalheTela(palavra: fado));
    await tester.tap(naTela(find.text('Favoritar')));
    await tester.pumpAndSettle();
    expect(estado.favoritas, [fado]);
    await tester.tap(naTela(find.text('Favoritada')));
    await tester.pumpAndSettle();
    expect(estado.favoritas, isEmpty);
    expect(naTela(find.text('Favoritar')), findsOneWidget);
  });

  for (final (nome, id) in [
    ('Deuses e assombros', 'mitos'),
    ('Latim', 'latim'),
  ]) {
    testWidgets('toque em $nome abre T8 e volta para T5', (tester) async {
      await abrirApp(tester, tela: DetalheTela(palavra: fado));
      await tester.ensureVisible(naTela(find.text(nome)));
      await tester.pumpAndSettle();
      await tester.tap(naTela(find.text(nome)));
      await tester.pumpAndSettle();
      final tela = tester.widget<CategoriaTela>(find.byType(CategoriaTela));
      expect(tela.categoria.id, id);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(naTela(find.text(nome)).hitTestable(), findsOneWidget);
    });
  }

  testWidgets('C5 para 16 acima da área do sistema ao rolar', (tester) async {
    tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
    await abrirApp(tester, tela: DetalheTela(palavra: fado));
    expect(tester.getRect(find.byType(AcoesPalavra)).center.dy, 552);
    await tester.drag(naTela(find.byType(Scrollable)), const Offset(0, -2000));
    await tester.pumpAndSettle();
    final acoes = tester.getRect(find.byType(AcoesPalavra));
    expect(acoes.bottom, 844 - 34 - 16);
    expect(
      tester.getRect(naTela(find.text('Latim'))).bottom,
      lessThanOrEqualTo(acoes.top),
    );
  });

  // "serendipidade" é a palavra mais larga.
  for (final id in [29, 80]) {
    testWidgets('320 × 568 com texto a 200%, sem corte: $id', (tester) async {
      tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
      final p = palavra(id);
      final estado = await abrirApp(
        tester,
        estado: await criarEstado(relogio: () => DateTime(2027, 6)),
        tela: DetalheTela(palavra: p),
        tamanho: const Size(320, 568),
        escalaTexto: 2,
      );
      final titulo = tester.getRect(naTela(find.text(p.palavra)));
      expect(titulo.right, lessThanOrEqualTo(296.01));
      expect(find.byTooltip('Voltar').hitTestable(), findsOneWidget);
      final origem = naTela(find.text(estado.acervo.origemDe(p).nome));
      await tester.drag(
        naTela(find.byType(Scrollable)),
        const Offset(0, -9000),
      );
      await tester.pumpAndSettle();
      expect(origem.hitTestable(), findsOneWidget);
    });
  }
}
