import 'package:etymon/componentes/campo.dart';
import 'package:etymon/componentes/campo_busca.dart';
import 'package:etymon/componentes/item_lista.dart';
import 'package:etymon/design/cores.dart';
import 'package:etymon/estado/estado_app.dart';
import 'package:etymon/telas/detalhe_tela.dart';
import 'package:etymon/telas/lexico_tela.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoio.dart';

final _tela = find.byType(LexicoTela);
final _campo = find.descendant(of: _tela, matching: find.byType(TextField));
final _itens = find.descendant(of: _tela, matching: find.byType(ItemLista));

Finder _texto(String texto) =>
    find.descendant(of: _tela, matching: find.text(texto));

ScrollPosition _posicao(WidgetTester tester) => tester
    .state<ScrollableState>(
      find
          .descendant(
            of: find.descendant(
              of: _tela,
              matching: find.byType(CustomScrollView),
            ),
            matching: find.byType(Scrollable),
          )
          .first,
    )
    .position;

bool _emFoco(WidgetTester tester) =>
    tester.widget<TextField>(_campo).focusNode!.hasFocus;

Future<void> _abrir(
  WidgetTester tester, {
  Size tamanho = const Size(390, 844),
  double escalaTexto = 1,
  Brightness brilho = Brightness.light,
}) async {
  final estado = await criarEstado();
  estado.irPara(Aba.lexico);
  await abrirApp(
    tester,
    estado: estado,
    tamanho: tamanho,
    escalaTexto: escalaTexto,
    brilho: brilho,
  );
}

Future<void> _buscar(WidgetTester tester, String busca) async {
  await tester.enterText(_campo, busca);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(carregarFontes);

  testWidgets('lista da mais recente para a mais antiga', (tester) async {
    await _abrir(tester);
    expect(_texto('Léxico'), findsOneWidget);
    expect(
      tester
          .widgetList<ItemLista>(_itens)
          .take(4)
          .map((i) => i.palavra.palavra),
      ['saudade', 'orangotango', 'fado', 'tangerina'],
    );
    expect(_texto('24 de dezembro'), findsOneWidget);
    expect(_texto('330 palavras'), findsNothing);

    _posicao(tester).jumpTo(_posicao(tester).maxScrollExtent);
    await tester.pumpAndSettle();
    expect(tester.widget<ItemLista>(_itens.last).palavra.id, 397);
  });

  testWidgets('busca enquanto digita, sem acentos nem maiúsculas', (
    tester,
  ) async {
    await _abrir(tester);
    await _buscar(tester, ' MAGO ');
    expect(_texto('1 palavra'), findsOneWidget);
    expect(tester.widget<ItemLista>(_itens).palavra.palavra, 'mágoa');

    await _buscar(tester, '   ');
    expect(_itens, findsWidgets);
    expect(_texto('330 palavras'), findsNothing);
  });

  testWidgets('sem resultado, inclusive para palavra futura', (tester) async {
    await _abrir(tester);
    await _buscar(tester, 'serendipidade ');
    expect(_itens, findsNothing);
    expect(_texto('Nada encontrado para "serendipidade"'), findsOneWidget);
    expect(
      _texto('A busca inclui só as palavras já publicadas.'),
      findsOneWidget,
    );
  });

  testWidgets('C7 muda entre vazio, em foco e preenchido', (tester) async {
    for (final (brilho, cores) in [
      (Brightness.light, Cores.claro),
      (Brightness.dark, Cores.escuro),
    ]) {
      await _abrir(tester, brilho: brilho);
      InputDecoration decoracao() =>
          tester.widget<TextField>(_campo).decoration!;

      expect(tester.getSize(_campo), const Size(280, 52));
      expect(decoracao().fillColor, cores.pastelNoCampo.withValues(alpha: .16));
      expect(decoracao().hintStyle!.color, cores.sobreCampo);
      expect(find.byTooltip('Limpar'), findsNothing);

      await tester.tap(_campo);
      await tester.pumpAndSettle();
      expect(decoracao().fillColor, cores.superficie);
      expect(decoracao().hintStyle!.color, cores.textoSuave);
      expect(find.byTooltip('Limpar'), findsNothing);

      await _buscar(tester, 'fado');
      expect(tester.getSize(_campo), const Size(280, 52));
      expect(tester.getSize(find.byTooltip('Limpar')), const Size(48, 48));
      await tester.tapAt(const Offset(200, 600));
      await tester.pumpAndSettle();
      expect(_emFoco(tester), isFalse);
      expect(decoracao().fillColor, cores.superficie);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('Limpar esvazia a busca e mantém o foco', (tester) async {
    await _abrir(tester);
    await tester.tap(_campo);
    await _buscar(tester, 'fado');
    await tester.tap(find.byTooltip('Limpar'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(_campo).controller!.text, isEmpty);
    expect(_emFoco(tester), isTrue);
    expect(tester.testTextInput.isVisible, isTrue);
    expect(find.byTooltip('Limpar'), findsNothing);
    expect(_texto('orangotango'), findsOneWidget);
  });

  testWidgets('com o teclado aberto, rolar a lista o fecha', (tester) async {
    await _abrir(tester);
    await tester.tap(_campo);
    tester.view.viewInsets = const FakeViewPadding(bottom: 336);
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.dragFrom(const Offset(200, 400), const Offset(0, -150));
    await tester.pumpAndSettle();
    expect(_posicao(tester).pixels, greaterThan(100));
    expect(_emFoco(tester), isFalse);
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('mudar a busca volta a lista ao topo', (tester) async {
    await _abrir(tester);
    _posicao(tester).jumpTo(900);
    await _buscar(tester, 'a');
    expect(_posicao(tester).pixels, 0);

    _posicao(tester).jumpTo(300);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Limpar'));
    await tester.pumpAndSettle();
    expect(_posicao(tester).pixels, 0);
  });

  testWidgets(
    'ao voltar de T5, mantém a posição, a busca e o teclado fechado',
    (tester) async {
      await _abrir(tester);
      await tester.tap(_campo);
      await _buscar(tester, 'a');
      _posicao(tester).jumpTo(300);
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(200, 500));
      await tester.pumpAndSettle();
      expect(find.byType(DetalheTela), findsOneWidget);

      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();
      expect(find.byType(DetalheTela), findsNothing);
      expect(_posicao(tester).pixels, 300);
      expect(tester.widget<TextField>(_campo).controller!.text, 'a');
      expect(_emFoco(tester), isFalse);
    },
  );

  testWidgets('o alto fica fixo no tamanho comum', (tester) async {
    await _abrir(tester, tamanho: const Size(320, 568));
    _posicao(tester).jumpTo(500);
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(
        find.descendant(of: _tela, matching: find.byType(CampoTitulo)),
      ),
      Offset.zero,
    );
  });

  testWidgets('320 × 568 com texto a 200%: o alto rola com a lista', (
    tester,
  ) async {
    await _abrir(tester, tamanho: const Size(320, 568), escalaTexto: 2);
    await tester.tap(_campo);
    tester.view.viewInsets = const FakeViewPadding(bottom: 253);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    for (final busca in ['a', 'azeitona']) {
      await _buscar(tester, busca);
      expect(tester.takeException(), isNull);
      expect(_campo.hitTestable(), findsOneWidget);
    }
    await _buscar(tester, 'a');
    await tester.dragFrom(const Offset(160, 290), const Offset(0, -280));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(_itens.hitTestable(), findsWidgets);
    expect(find.byType(CampoBusca).hitTestable(), findsNothing);

    _posicao(tester).jumpTo(0);
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(_campo).controller!.text, 'a');
  });

  testWidgets('o verde continua atrás da barra de status ao rolar', (
    tester,
  ) async {
    tester.view.padding = const FakeViewPadding(top: 24);
    await _abrir(tester, tamanho: const Size(320, 568), escalaTexto: 2);
    _posicao(tester).jumpTo(600);
    await tester.pumpAndSettle();
    expect(await corNoAlto(tester), Cores.claro.campo);
  });

  testWidgets('leitor de tela: campo com nome e toques de 48', (tester) async {
    final semantica = tester.ensureSemantics();
    await _abrir(tester);
    expect(find.bySemanticsLabel('Buscar uma palavra'), findsOneWidget);
    await _buscar(tester, 'fado');
    expect(find.bySemanticsLabel('Buscar uma palavra'), findsOneWidget);
    expect(
      tester.getSemantics(_campo),
      isSemantics(isTextField: true, value: 'fado'),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantica.dispose();
  });
}
