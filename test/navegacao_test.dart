import 'package:etymon/componentes/navegacao_inferior.dart';
import 'package:etymon/estado/estado_app.dart';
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
}
