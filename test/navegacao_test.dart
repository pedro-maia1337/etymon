import 'package:etymon/componentes/navegacao_inferior.dart';
import 'package:etymon/estado/estado_app.dart';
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
}
