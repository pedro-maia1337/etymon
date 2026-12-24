import 'package:etymon/componentes/caneluras.dart';
import 'package:etymon/componentes/estado_vazio.dart';
import 'package:etymon/componentes/item_lista.dart';
import 'package:etymon/estado/estado_app.dart';
import 'package:etymon/telas/detalhe_tela.dart';
import 'package:etymon/telas/favoritos_tela.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoio.dart';

const celularPequeno = Size(320, 568);

Future<EstadoApp> comFavoritas(List<int> ids) async {
  final estado = await criarEstado(
    guardado: {
      'boasVindasVistas': true,
      'favoritas': [for (final id in ids) '$id'],
    },
  );
  return estado..irPara(Aba.favoritos);
}

Finder naTela(Finder alvo) =>
    find.descendant(of: find.byType(FavoritosTela), matching: alvo);

List<int> idsNaTela(WidgetTester tester) => [
  for (final item in tester.widgetList<ItemLista>(
    naTela(find.byType(ItemLista)),
  ))
    item.palavra.id,
];

void main() {
  setUpAll(carregarFontes);

  testWidgets('lista da favoritada mais recente para a mais antiga', (
    tester,
  ) async {
    await abrirApp(tester, estado: await comFavoritas([8, 31, 21]));
    expect(idsNaTela(tester), [8, 31, 21]);
    expect(naTela(find.text('Favoritos')), findsOneWidget);
    expect(naTela(find.text('saudade')), findsOneWidget);
    expect(naTela(find.byType(EstadoVazio)), findsNothing);
  });

  testWidgets('reage na hora ao favoritar e ao remover', (tester) async {
    final estado = await abrirApp(tester, estado: await comFavoritas([]));
    final [recente, anterior, ...] = estado.acervo.liberadas;
    expect(naTela(find.byType(EstadoVazio)), findsOneWidget);

    estado.alternarFavorita(recente);
    await tester.pump();
    expect(idsNaTela(tester), [recente.id]);

    estado.alternarFavorita(anterior);
    await tester.pump();
    expect(idsNaTela(tester), [anterior.id, recente.id]);

    estado
      ..alternarFavorita(anterior)
      ..alternarFavorita(recente);
    await tester.pump();
    expect(naTela(find.byType(EstadoVazio)), findsOneWidget);
  });

  testWidgets('vazio mostra o marcador e a orientação', (tester) async {
    tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
    await abrirApp(tester, estado: await comFavoritas([]));
    expect(naTela(find.text('Nenhuma palavra guardada')), findsOneWidget);
    expect(
      naTela(
        find.text('Toque em Favoritar em uma palavra para encontrá-la aqui.'),
      ),
      findsOneWidget,
    );
    final caneluras = naTela(find.byType(Caneluras));
    expect(tester.widget<Caneluras>(caneluras).figura, 'marcador');
    expect(tester.getRect(caneluras), const Rect.fromLTWH(0, 168, 390, 264));
  });

  testWidgets('o toque em uma palavra abre T5', (tester) async {
    await abrirApp(tester, estado: await comFavoritas([31, 21]));
    await tester.tap(naTela(find.text('saudade')));
    await tester.pumpAndSettle();
    expect(tester.widget<DetalheTela>(find.byType(DetalheTela)).palavra.id, 31);
  });

  testWidgets('31 favoritas em tela pequena com texto a 200%', (tester) async {
    await abrirApp(
      tester,
      estado: await comFavoritas([for (var id = 1; id <= 31; id++) id]),
      tamanho: celularPequeno,
      escalaTexto: 2,
    );
    await tester.scrollUntilVisible(
      naTela(find.text('saudade')),
      200,
      scrollable: naTela(find.byType(Scrollable)),
      maxScrolls: 100,
    );
    expect(naTela(find.text('saudade')).hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('vazio rola em tela pequena com texto a 200%', (tester) async {
    await abrirApp(
      tester,
      estado: await comFavoritas([]),
      tamanho: celularPequeno,
      escalaTexto: 2,
    );
    final orientacao = naTela(find.textContaining('Toque em Favoritar'));
    expect(orientacao.hitTestable(), findsNothing);
    await tester.drag(
      naTela(find.byType(SingleChildScrollView)),
      const Offset(0, -900),
    );
    await tester.pumpAndSettle();
    expect(orientacao.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
