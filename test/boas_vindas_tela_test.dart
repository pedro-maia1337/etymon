import 'dart:io';

import 'package:etymon/app.dart';
import 'package:etymon/dados/palavra.dart';
import 'package:etymon/design/cores.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final saudade = lerPalavras(File('palavras.json').readAsStringSync())[30];

  setUpAll(() async {
    Future<void> carregar(String familia, List<String> arquivos) {
      final fonte = FontLoader(familia);
      for (final a in arquivos) {
        fonte.addFont(rootBundle.load('assets/fontes/$a.ttf'));
      }
      return fonte.load();
    }

    await carregar('EB Garamond', ['EBGaramond-Regular', 'EBGaramond-Italic']);
    await carregar('Commissioner', [
      'Commissioner-Regular',
      'Commissioner-Medium',
    ]);
  });

  Future<void> abrir(WidgetTester tester, Size tamanho) async {
    tester.view
      ..physicalSize = tamanho
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(EtymonApp(palavraDoDia: saudade));
  }

  testWidgets('mostra os textos da bíblia e a palavra do dia', (tester) async {
    await abrir(tester, const Size(390, 844));
    for (final texto in [
      'etymon',
      'Uma palavra por dia, e a história que ela carrega.',
      'saudade',
      saudade.resumo,
      'Adicionar widget',
      'Agora não',
    ]) {
      expect(find.text(texto), findsOneWidget);
    }
    for (final botao in tester.widgetList(find.byType(TextButton))) {
      expect(
        tester.getSize(find.byWidget(botao)).height,
        greaterThanOrEqualTo(48),
      );
    }
  });

  testWidgets('segue o tema do sistema', (tester) async {
    Color? fundo() =>
        tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor;

    await abrir(tester, const Size(390, 844));
    expect(fundo(), Cores.claro.campo);

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpAndSettle();
    expect(fundo(), Cores.escuro.campo);
  });

  testWidgets('em tela pequena com texto a 200%, rola sem cortar', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await abrir(tester, const Size(320, 568));
    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(find.text('Agora não'), 200);
    expect(find.text('Agora não').hitTestable(), findsOneWidget);
  });
}
