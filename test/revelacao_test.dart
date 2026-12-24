import 'package:etymon/componentes/caneluras.dart';
import 'package:etymon/componentes/pagina_palavra.dart';
import 'package:etymon/estado/estado_app.dart';
import 'package:etymon/navegacao.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoio.dart';

/// Quanto a letra de T2 está formada na esquerda, no meio e na direita.
List<double> _letra(WidgetTester tester) {
  final caneluras = tester.widget<Caneluras>(
    find.descendant(
      of: find.byType(PaginaPalavra).first,
      matching: find.byType(Caneluras),
    ),
  );
  final f = caneluras.inscricao!.value.engrossado;
  return [f(0), f(.5), f(1)];
}

void main() {
  setUpAll(carregarFontes);

  test('os sulcos engrossam da esquerda para a direita', () {
    expect(Inscricao.revelar(0, 0), 0);
    expect(Inscricao.revelar(.3, 0), greaterThan(Inscricao.revelar(.3, .3)));
    expect(Inscricao.revelar(.4, 1), 0);
    for (final x in [0.0, .5, 1.0]) {
      expect(Inscricao.revelar(1, x), 1);
    }
  });

  test('uma vez por dia, e o dia fica guardado', () async {
    var agora = estreia;
    final estado = await criarEstado(relogio: () => agora);
    expect(estado.faltaRevelar, isTrue);
    estado.marcarRevelada();
    expect(estado.faltaRevelar, isFalse);
    agora = DateTime(2026, 12, 25);
    estado.atualizarDia();
    expect(estado.faltaRevelar, isTrue);

    final reaberto = await criarEstado(guardado: {'reveladaEm': '2026-12-24'});
    expect(reaberto.faltaRevelar, isFalse);
  });

  testWidgets('revela ao virar o dia, com o texto já pronto', (tester) async {
    var agora = estreia;
    final estado = await criarEstado(relogio: () => agora);
    await abrirApp(tester, estado: estado);
    expect(_letra(tester), [1, 1, 1]);
    expect(estado.faltaRevelar, isFalse);

    agora = DateTime(2026, 12, 25);
    estado.atualizarDia();
    await tester.pump();
    expect(_letra(tester), [0, 0, 0]);
    expect(find.text(estado.acervo.palavraDoDia.resumo), findsWidgets);
    await tester.pump(const Duration(milliseconds: 500));
    final meio = _letra(tester);
    expect(meio.first, greaterThan(.9));
    expect(meio.last, 0);
    await tester.pump(const Duration(milliseconds: 700));
    expect(_letra(tester), [1, 1, 1]);
  });

  testWidgets('com outra tela na frente, espera T2 aparecer', (tester) async {
    var agora = estreia;
    final estado = await criarEstado(relogio: () => agora);
    await abrirApp(tester, estado: estado);
    abrirAjustes(tester.element(find.byType(PaginaPalavra)));
    await tester.pumpAndSettle();
    agora = DateTime(2026, 12, 25);
    estado.atualizarDia();
    await tester.pumpAndSettle();
    expect(estado.faltaRevelar, isTrue);

    navegador.currentState!.pop();
    await tester.pump();
    expect(estado.faltaRevelar, isFalse);
    await tester.pumpAndSettle();
    expect(_letra(tester), [1, 1, 1]);
  });

  testWidgets('em outra aba, espera a pessoa voltar para Hoje', (tester) async {
    var agora = estreia;
    final estado = await criarEstado(relogio: () => agora);
    await abrirApp(tester, estado: estado);
    estado.irPara(Aba.lexico);
    await tester.pumpAndSettle();
    agora = DateTime(2026, 12, 25);
    estado.atualizarDia();
    await tester.pumpAndSettle();
    expect(estado.faltaRevelar, isTrue);

    estado.irPara(Aba.hoje);
    await tester.pump();
    expect(_letra(tester).last, 0);
    await tester.pumpAndSettle();
    expect(estado.faltaRevelar, isFalse);
    expect(_letra(tester), [1, 1, 1]);
  });

  testWidgets('com movimento reduzido, a letra aparece pronta', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    var agora = estreia;
    final estado = await criarEstado(relogio: () => agora);
    await abrirApp(tester, estado: estado);
    agora = DateTime(2026, 12, 25);
    estado.atualizarDia();
    await tester.pump();
    expect(_letra(tester), [1, 1, 1]);
    expect(estado.faltaRevelar, isFalse);
  });

  testWidgets('ao rolar, a letra afina e volta', (tester) async {
    await abrirApp(tester);
    final posicao = tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byType(PaginaPalavra),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position;
    posicao.jumpTo(130);
    await tester.pump();
    expect(_letra(tester), [.5, .5, .5]);
    posicao.jumpTo(300);
    await tester.pump();
    expect(_letra(tester), [0, 0, 0]);
    posicao.jumpTo(0);
    await tester.pump();
    expect(_letra(tester), [1, 1, 1]);
  });
}
