import 'package:etymon/componentes/campo.dart';
import 'package:etymon/componentes/caneluras.dart';
import 'package:etymon/componentes/icone.dart';
import 'package:etymon/componentes/item_lista.dart';
import 'package:etymon/dados/conteudo.dart';
import 'package:etymon/design/desenhos.dart';
import 'package:etymon/telas/categoria_tela.dart';
import 'package:etymon/telas/detalhe_tela.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoio.dart';

Categoria categoria(String id) =>
    [...conteudo.temas, ...conteudo.origens].firstWhere((c) => c.id == id);

Finder naTela(Finder f) =>
    find.descendant(of: find.byType(CategoriaTela), matching: f);

List<String> palavrasNaTela(WidgetTester tester) => [
  for (final item in tester.widgetList<ItemLista>(
    naTela(find.byType(ItemLista)),
  ))
    item.palavra.palavra,
];

void main() {
  setUpAll(carregarFontes);

  void simularAreaDoSistema(WidgetTester tester) =>
      tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);

  testWidgets('tema: figura, nome em duas linhas, quantidade e lista', (
    tester,
  ) async {
    simularAreaDoSistema(tester);
    await abrirApp(
      tester,
      tela: CategoriaTela(categoria: categoria('sentimentos')),
    );
    expect(naTela(find.text('Por dentro da gente')), findsOneWidget);
    expect(naTela(find.text('30 palavras')), findsOneWidget);
    expect(palavrasNaTela(tester).first, 'saudade');

    final caneluras = naTela(find.byType(Caneluras));
    expect(tester.widget<Caneluras>(caneluras).figura, 'sentimentos');
    expect(tester.getRect(caneluras), const Rect.fromLTWH(0, 100, 390, 160));
    expect(tester.getSize(naTela(find.byType(Campo))).height, 452);
  });

  testWidgets('tema com nome de uma linha tem campo menor', (tester) async {
    simularAreaDoSistema(tester);
    await abrirApp(tester, tela: CategoriaTela(categoria: categoria('mesa')));
    expect(tester.getSize(naTela(find.byType(Campo))).height, 416);
  });

  testWidgets('origem: ícone, nome, quantidade, faixa na base e lista', (
    tester,
  ) async {
    simularAreaDoSistema(tester);
    await abrirApp(tester, tela: CategoriaTela(categoria: categoria('arabe')));
    expect(naTela(find.text('Árabe')), findsOneWidget);
    expect(naTela(find.text('15 palavras')), findsOneWidget);
    expect(palavrasNaTela(tester).take(2), ['cifra', 'café']);

    final icone = naTela(
      find.byWidgetPredicate(
        (w) => w is Icone && w.desenho == iconesOrigem['arabe'],
      ),
    );
    expect(tester.getSize(icone), const Size(40, 40));
    expect(tester.getSize(naTela(find.byType(Campo))).height, 312);
    expect(
      tester.getRect(naTela(find.byType(Caneluras))),
      const Rect.fromLTWH(0, 288, 390, 24),
    );
  });

  testWidgets('quantidade no singular', (tester) async {
    // No conteúdo real, toda categoria já estreia com mais de uma.
    final xicara = conteudo.palavras[20];
    final estado = await criarEstado(
      outroConteudo: Conteudo(
        palavras: [xicara],
        temas: conteudo.temas,
        origens: conteudo.origens,
      ),
    );
    await abrirApp(
      tester,
      estado: estado,
      tela: CategoriaTela(categoria: categoria('indigenas')),
    );
    expect(naTela(find.text('1 palavra')), findsOneWidget);
    expect(palavrasNaTela(tester), hasLength(1));
  });

  testWidgets('o toque em uma palavra abre T5', (tester) async {
    await abrirApp(tester, tela: CategoriaTela(categoria: categoria('arabe')));
    await tester.tap(naTela(find.text('café')));
    await tester.pumpAndSettle();
    final detalhe = tester.widget<DetalheTela>(find.byType(DetalheTela));
    expect(detalhe.palavra.palavra, 'café');
  });

  testWidgets('voltar fecha a tela', (tester) async {
    await abrirApp(tester, tela: CategoriaTela(categoria: categoria('arabe')));
    await tester.tap(find.byTooltip('Voltar').hitTestable());
    await tester.pumpAndSettle();
    expect(find.byType(CategoriaTela), findsNothing);
  });

  testWidgets('lista longa: preguiçosa, rola com o campo e respeita a base', (
    tester,
  ) async {
    simularAreaDoSistema(tester);
    final estado = await criarEstado(relogio: () => DateTime(2027, 12, 1));
    final latim = categoria('latim');
    final todas = estado.acervo.daCategoria(latim);
    await abrirApp(
      tester,
      estado: estado,
      tela: CategoriaTela(categoria: latim),
    );
    expect(todas.length, greaterThan(50));
    expect(palavrasNaTela(tester).length, lessThan(20));

    final rolagem = tester.state<ScrollableState>(
      naTela(find.byType(Scrollable)).first,
    );
    // A extensão de uma lista preguiçosa é estimada até chegar ao fim.
    while (rolagem.position.extentAfter > 0) {
      rolagem.position.jumpTo(rolagem.position.maxScrollExtent);
      await tester.pump();
    }
    expect(naTela(find.byType(Campo)), findsNothing);
    final ultimo = naTela(find.byType(ItemLista)).last;
    expect(tester.widget<ItemLista>(ultimo).palavra, todas.last);
    expect(tester.getRect(ultimo).bottom, moreOrLessEquals(844 - 34));
  });

  for (final c in [...conteudo.temas, ...conteudo.origens]) {
    testWidgets('320 × 568 com texto a 200%: ${c.id}', (tester) async {
      final estado = await criarEstado();
      await abrirApp(
        tester,
        estado: estado,
        tela: CategoriaTela(categoria: c),
        tamanho: const Size(320, 568),
        escalaTexto: 2,
      );
      final palavras = estado.acervo.daCategoria(c);
      if (palavras.isEmpty) return;
      await tester.scrollUntilVisible(
        naTela(find.text(palavras.last.resumo)),
        200,
        scrollable: naTela(find.byType(Scrollable)).first,
        maxScrolls: 500,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
