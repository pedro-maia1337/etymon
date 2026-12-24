import 'package:etymon/design/cores.dart';
import 'package:etymon/telas/casca.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoio.dart';

void main() {
  setUpAll(carregarFontes);

  testWidgets('mostra os textos da bíblia e a palavra do dia', (tester) async {
    await abrirApp(tester, estado: await criarEstado(guardado: {}));
    for (final texto in [
      'εtymon',
      'Uma palavra por dia, e a história que ela carrega.',
      'saudade',
      'Adicionar widget',
      'Agora não',
    ]) {
      expect(find.text(texto), findsOneWidget);
    }
  });

  testWidgets('"Agora não" vai para o app e não volta a aparecer', (
    tester,
  ) async {
    final estado = await abrirApp(
      tester,
      estado: await criarEstado(guardado: {}),
    );
    await tester.tap(find.text('Agora não'));
    await tester.pumpAndSettle();
    expect(find.byType(Casca), findsOneWidget);
    expect(estado.boasVindasVistas, isTrue);
  });

  testWidgets(
    '"Adicionar widget" abre o guia e, ao fechar, vai para o app',
    (tester) async {
      final estado = await abrirApp(
        tester,
        estado: await criarEstado(guardado: {}),
      );
      await tester.tap(find.text('Adicionar widget'));
      await tester.pumpAndSettle();
      expect(find.text('Como adicionar o widget'), findsOneWidget);
      expect(estado.boasVindasVistas, isFalse);
      expect(find.byType(Casca), findsNothing);

      await tester.tapAt(const Offset(195, 40));
      await tester.pumpAndSettle();
      expect(find.text('Como adicionar o widget'), findsNothing);
      expect(find.byType(Casca), findsOneWidget);
      expect(estado.boasVindasVistas, isTrue);
      expect(tester.takeException(), isNull);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  testWidgets('com o pedido do sistema, não abre o guia', (tester) async {
    final estado = await abrirApp(
      tester,
      estado: await criarEstado(guardado: {}),
      pedidoWidget: true,
    );
    await tester.tap(find.text('Adicionar widget'));
    await tester.pumpAndSettle();
    expect(find.text('Como adicionar o widget'), findsNothing);
    expect(find.byType(Casca), findsOneWidget);
    expect(estado.boasVindasVistas, isTrue);
  });

  testWidgets('segue o tema do sistema', (tester) async {
    await abrirApp(
      tester,
      estado: await criarEstado(guardado: {}),
      brilho: Brightness.dark,
    );
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      Cores.escuro.campo,
    );
  });

  testWidgets('em tela pequena com texto a 200%, rola sem cortar', (
    tester,
  ) async {
    await abrirApp(
      tester,
      estado: await criarEstado(guardado: {}),
      tamanho: const Size(320, 568),
      escalaTexto: 2,
    );
    final nome = find.text('εtymon');
    expect(tester.getRect(nome).right, lessThanOrEqualTo(320 - 24));
    expect(
      tester
          .renderObject<RenderParagraph>(
            find.descendant(of: nome, matching: find.byType(RichText)),
          )
          .size
          .height,
      moreOrLessEquals(104),
      reason: 'o nome fica em uma linha',
    );
    await tester.scrollUntilVisible(find.text('Agora não'), 200);
    expect(find.text('Agora não').hitTestable(), findsOneWidget);
  });
}
