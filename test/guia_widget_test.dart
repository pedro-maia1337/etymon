import 'package:etymon/componentes/guia_widget.dart';
import 'package:etymon/design/cores.dart';
import 'package:etymon/navegacao.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoio.dart';

const _titulo = 'Como adicionar o widget';
const _passos = {
  TargetPlatform.android: [
    'Toque e segure um espaço vazio da tela inicial.',
    'Toque em Widgets e procure εtymon.',
    'Arraste o widget para a tela.',
  ],
  TargetPlatform.iOS: [
    'Toque e segure um espaço vazio da tela inicial.',
    'Toque em Editar e em Adicionar Widget.',
    'Procure εtymon e escolha o tamanho.',
  ],
};

void main() {
  setUpAll(carregarFontes);

  /// Abre o guia e devolve uma função que diz se ele já terminou.
  Future<bool Function()> abrirGuia(WidgetTester tester) async {
    var terminou = false;
    abrirGuiaWidget(navegador.currentContext!).then((_) => terminou = true);
    await tester.pumpAndSettle();
    return () => terminou;
  }

  testWidgets(
    'mostra os três passos da plataforma, em ordem',
    (tester) async {
      await abrirApp(tester);
      await abrirGuia(tester);
      final folha = find.byType(BottomSheet);
      final textos = tester
          .widgetList<Text>(
            find.descendant(of: folha, matching: find.byType(Text)),
          )
          .map((t) => t.data)
          .toList();
      final passos = _passos[debugDefaultTargetPlatformOverride]!;
      expect(textos, [
        _titulo,
        for (final (i, passo) in passos.indexed) ...['${i + 1}', passo],
      ]);
    },
    variant: TargetPlatformVariant(_passos.keys.toSet()),
  );

  testWidgets('número em EB Garamond 48, na cor verde do tema', (tester) async {
    await abrirApp(tester, brilho: Brightness.dark);
    await abrirGuia(tester);
    final estilo = tester.widget<Text>(find.text('1')).style!;
    expect(estilo.fontFamily, 'EB Garamond');
    expect(estilo.fontSize, 48);
    expect(estilo.color, Cores.escuro.verde);
  });

  testWidgets('fecha ao tocar fora', (tester) async {
    await abrirApp(tester);
    final terminou = await abrirGuia(tester);
    expect(terminou(), isFalse);
    await tester.tapAt(const Offset(195, 40));
    await tester.pumpAndSettle();
    expect(find.text(_titulo), findsNothing);
    expect(terminou(), isTrue);
  });

  testWidgets('fecha ao arrastar para baixo', (tester) async {
    await abrirApp(tester);
    final terminou = await abrirGuia(tester);
    await tester.fling(find.text(_titulo), const Offset(0, 400), 1500);
    await tester.pumpAndSettle();
    expect(find.text(_titulo), findsNothing);
    expect(terminou(), isTrue);
  });

  testWidgets(
    'em tela pequena com texto a 200%, rola até o último passo',
    (tester) async {
      await abrirApp(tester, tamanho: const Size(320, 568), escalaTexto: 2);
      await abrirGuia(tester);
      final ultimo = find.text(
        _passos[debugDefaultTargetPlatformOverride]!.last,
      );
      await tester.ensureVisible(ultimo);
      await tester.pumpAndSettle();
      expect(ultimo.hitTestable(), findsOneWidget);
      expect(tester.getRect(ultimo).right, lessThanOrEqualTo(320 - 24));
      expect(tester.getRect(ultimo).bottom, lessThanOrEqualTo(568));
    },
    variant: TargetPlatformVariant(_passos.keys.toSet()),
  );
}
