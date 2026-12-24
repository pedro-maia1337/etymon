import 'package:etymon/componentes/caneluras.dart';
import 'package:etymon/componentes/navegacao_inferior.dart';
import 'package:etymon/estado/estado_app.dart';
import 'package:etymon/telas/hoje_tela.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoio.dart';

void main() {
  setUpAll(carregarFontes);

  testWidgets('C1 fica na base e troca de aba', (tester) async {
    final estado = await abrirApp(tester);
    final barra = tester.getRect(find.byType(NavegacaoInferior));
    expect(barra.bottom, 844);
    expect(barra.height, lessThan(90));
    for (final (nome, aba) in [
      ('Léxico', Aba.lexico),
      ('Categorias', Aba.categorias),
      ('Favoritos', Aba.favoritos),
      ('Hoje', Aba.hoje),
    ]) {
      await tester.tap(
        find.descendant(
          of: find.byType(NavegacaoInferior),
          matching: find.text(nome),
        ),
      );
      await tester.pumpAndSettle();
      expect(estado.aba, aba);
    }
  });

  testWidgets('em tela pequena com texto a 200%, os nomes cabem inteiros', (
    tester,
  ) async {
    await abrirApp(tester, tamanho: const Size(320, 568), escalaTexto: 2);
    final nome = find.descendant(
      of: find.byType(NavegacaoInferior),
      matching: find.text('Categorias'),
    );
    expect(tester.getRect(nome).width, lessThanOrEqualTo(76));
    expect(
      tester.renderObject<RenderParagraph>(nome).didExceedMaxLines,
      isFalse,
    );
  });

  testWidgets('deslizar passa à aba vizinha e para nas pontas', (tester) async {
    final estado = await abrirApp(tester);
    Future<void> deslizar(double dx) async {
      await tester.fling(find.byType(PageView), Offset(dx, 0), 1000);
      await tester.pumpAndSettle();
    }

    for (final aba in [
      Aba.lexico,
      Aba.categorias,
      Aba.favoritos,
      Aba.favoritos,
    ]) {
      await deslizar(-250);
      expect(estado.aba, aba);
    }
    for (final aba in [Aba.categorias, Aba.lexico, Aba.hoje, Aba.hoje]) {
      await deslizar(250);
      expect(estado.aba, aba);
    }
    expect(find.byType(HojeTela).hitTestable(), findsOneWidget);
  });

  testWidgets('ao deslizar, a aba guarda a posição e o teclado fecha', (
    tester,
  ) async {
    final estado = await abrirApp(tester);
    estado.irPara(Aba.lexico);
    await tester.pumpAndSettle();
    await tester.drag(find.text('orangotango'), const Offset(0, -400));
    await tester.pumpAndSettle();
    final antes = tester.getTopLeft(find.text('julho'));

    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.fling(find.byType(PageView), const Offset(-250, 0), 1000);
    await tester.pumpAndSettle();
    expect(estado.aba, Aba.categorias);
    expect(tester.testTextInput.isVisible, isFalse);

    await tester.fling(find.byType(PageView), const Offset(250, 0), 1000);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('julho')), antes);
  });

  testWidgets('Hoje mostra a inicial do dia, que muda com a palavra', (
    tester,
  ) async {
    var agora = estreia;
    final estado = await abrirApp(
      tester,
      estado: await criarEstado(relogio: () => agora),
    );
    final ficha = find.descendant(
      of: find.byType(NavegacaoInferior),
      matching: find.byType(Caneluras),
    );
    expect(tester.widget<Caneluras>(ficha).palavra, 'saudade');
    expect(tester.getSize(ficha), const Size(52, 32));
    double topo(String nome) => tester
        .getTopLeft(
          find.descendant(
            of: find.byType(NavegacaoInferior),
            matching: find.text(nome),
          ),
        )
        .dy;
    expect(topo('Hoje'), topo('Léxico'));

    agora = DateTime(2026, 12, 25);
    estado.atualizarDia();
    await tester.pumpAndSettle();
    expect(tester.widget<Caneluras>(ficha).palavra, 'azeite');
  });
}
