import 'package:etymon/componentes/icone.dart';
import 'package:etymon/componentes/pagina_palavra.dart';
import 'package:etymon/dados/formatos.dart';
import 'package:etymon/dados/palavra.dart';
import 'package:etymon/design/cores.dart';
import 'package:etymon/design/tipografia.dart';
import 'package:etymon/servicos/compartilhar.dart';
import 'package:etymon/telas/categoria_tela.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoio.dart';

const _pequena = Size(320, 568);

Palavra _palavra(int id) => conteudo.palavras[id - 1];

/// A página sozinha, como em T5: sem C1.
Widget _pagina(Palavra palavra) => Scaffold(
  body: PaginaPalavra(palavra: palavra, barra: const SizedBox(height: 48)),
);

Finder _na(Finder alvo) =>
    find.descendant(of: find.byType(PaginaPalavra).last, matching: alvo);

final _acoes = _na(find.byType(AcoesPalavra));

Rect _campo(WidgetTester tester) => tester.getRect(
  _na(
    find.byWidgetPredicate(
      (w) =>
          w is ColoredBox &&
          (w.color == Cores.claro.campo || w.color == Cores.escuro.campo),
    ),
  ).first,
);

Future<void> _irAoFim(WidgetTester tester) async {
  final posicao = tester
      .state<ScrollableState>(_na(find.byType(Scrollable)).first)
      .position;
  posicao.jumpTo(posicao.maxScrollExtent);
  await tester.pumpAndSettle();
}

double _linhaDeBase(WidgetTester tester, Finder texto) {
  final caixa = tester.renderObject<RenderParagraph>(
    find.descendant(of: texto, matching: find.byType(RichText)),
  );
  final base = caixa.getDryBaseline(
    caixa.constraints,
    TextBaseline.alphabetic,
  )!;
  return caixa.localToGlobal(Offset(0, base)).dy;
}

void main() {
  setUpAll(carregarFontes);

  testWidgets('C3 segue a ordem da bíblia', (tester) async {
    final p = _palavra(31);
    await abrirApp(tester, tela: _pagina(p));
    final textos = [
      'XXXI',
      p.palavra,
      p.classe,
      p.resumo,
      p.significado,
      p.etimo!,
      p.historia,
      'Relacionadas',
      p.relacionadas.first,
      'Por dentro da gente',
    ];
    final topos = [
      for (final t in textos) tester.getRect(_na(find.text(t))).top,
    ];
    expect(topos, [...topos]..sort());
    expect(
      tester.getCenter(_na(find.text('Por dentro da gente'))).dy,
      tester.getCenter(_na(find.text('Latim'))).dy,
    );
    expect(_na(find.byType(Interponto)), findsNWidgets(4));
  });

  testWidgets('sem étimo, nada fica no lugar', (tester) async {
    final p = _palavra(141);
    expect(p.etimo, isNull);
    await abrirApp(tester, tela: _pagina(p));
    final significado = tester.getRect(_na(find.text(p.significado)));
    final historia = tester.getRect(_na(find.text(p.historia)));
    expect(historia.top - significado.bottom, 24);
  });

  testWidgets('sem relacionadas, o rótulo some', (tester) async {
    final p = _palavra(30);
    expect(p.relacionadas, isEmpty);
    await abrirApp(tester, tela: _pagina(p));
    expect(_na(find.text('Relacionadas')), findsNothing);
    expect(_na(find.byType(Interponto)), findsOneWidget);
  });

  // Em lotes: cada palavra abre uma tela por cima das anteriores.
  for (var lote = 0; lote * 50 < conteudo.palavras.length; lote++) {
    testWidgets('a palavra ocupa a largura, entre 64 e 108: lote $lote', (
      tester,
    ) async {
      tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
      for (final p in conteudo.palavras.skip(lote * 50).take(50)) {
        await abrirApp(tester, tela: _pagina(p));
        final texto = _na(find.text(p.palavra)).first;
        final area = tester.getRect(texto);
        final corpo = tester.widget<Text>(texto).style!.fontSize!;
        expect(area.left, 24);
        expect(area.right, lessThanOrEqualTo(366), reason: p.palavra);
        expect(corpo, inInclusiveRange(64, 108), reason: p.palavra);
        if (corpo < 108) expect(area.right, closeTo(364, 1), reason: p.palavra);
        expect(_campo(tester).bottom, closeTo(568, .5), reason: p.palavra);
        // A cauda de g, j, p, q e ç desce 29% do corpo.
        final cauda = Tipografia.temCauda(p.palavra) ? corpo * .29 : 0;
        final altoDaClasse =
            _linhaDeBase(tester, _na(find.text(p.classe)).first) - 14 * .76;
        expect(
          altoDaClasse - _linhaDeBase(tester, texto) - cauda,
          greaterThan(6),
          reason: p.palavra,
        );
        final numero = _na(find.text(romano(p.id))).first;
        expect(
          _linhaDeBase(tester, texto) -
              corpo * .71 -
              _linhaDeBase(tester, numero),
          greaterThan(6),
          reason: p.palavra,
        );
      }
    });
  }

  testWidgets('C5 sai da borda do campo e para 16 acima da base', (
    tester,
  ) async {
    tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
    await abrirApp(tester, tela: _pagina(_palavra(31)));
    expect(_campo(tester).bottom, 568);
    expect(tester.getSize(_acoes).height, 52);
    expect(tester.getCenter(_acoes).dy, 568);
    expect(tester.getRect(_acoes).right, 366);

    await _irAoFim(tester);
    expect(tester.getRect(_acoes).bottom, 844 - 34 - 16);
    for (final nome in ['Por dentro da gente', 'Latim']) {
      final link = tester.getRect(_na(find.widgetWithText(TextButton, nome)));
      expect(link.bottom, lessThan(tester.getRect(_acoes).top));
      expect(link.height, greaterThanOrEqualTo(48));
    }
  });

  for (final brilho in Brightness.values) {
    testWidgets('o verde fica atrás da barra de status ao rolar, $brilho', (
      tester,
    ) async {
      tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
      await abrirApp(tester, tela: _pagina(_palavra(31)), brilho: brilho);
      await _irAoFim(tester);
      final cores = brilho == Brightness.light ? Cores.claro : Cores.escuro;
      final tira = _na(
        find.byWidgetPredicate(
          (w) => w is ColoredBox && w.color == cores.campo,
        ),
      ).hitTestable(at: Alignment.topLeft);
      expect(tester.getRect(tira), const Rect.fromLTWH(0, 0, 390, 47));
    });
  }

  for (final escala in [1.0, 2.0]) {
    testWidgets('C5 nunca cobre os itens 1 a 3 em tela pequena, $escala', (
      tester,
    ) async {
      final p = _palavra(80);
      await abrirApp(
        tester,
        tela: _pagina(p),
        tamanho: _pequena,
        escalaTexto: escala,
      );
      final posicao = tester
          .state<ScrollableState>(_na(find.byType(Scrollable)).first)
          .position;
      for (var y = 0.0; y < 700; y += 20) {
        posicao.jumpTo(y);
        await tester.pump();
        final classe = tester.getRect(_na(find.text(p.classe)));
        final acoes = tester.getRect(_acoes);
        expect(acoes.top, greaterThanOrEqualTo(classe.bottom), reason: '$y');
      }
      expect(tester.getRect(_acoes).bottom, 568 - 16);
    });
  }

  testWidgets('favoritar muda o ícone e o nome, e volta atrás', (tester) async {
    final p = _palavra(29);
    final estado = await abrirApp(tester, tela: _pagina(p));
    double cheio() => tester
        .widget<Opacity>(
          find.descendant(of: _acoes, matching: find.byType(Opacity)),
        )
        .opacity;
    expect(cheio(), 0);

    await tester.tap(_na(find.text('Favoritar')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(cheio(), 1);
    expect(_na(find.text('Favoritada')), findsOneWidget);
    expect(estado.favoritas, [p]);

    await tester.tap(_na(find.text('Favoritada')));
    await tester.pumpAndSettle();
    expect(cheio(), 0);
    expect(_na(find.text('Favoritar')), findsOneWidget);
    expect(estado.favoritas, isEmpty);
  });

  testWidgets('"Só o texto" envia o texto da palavra', (tester) async {
    const canal = MethodChannel('dev.fluttercommunity.plus/share');
    final chamadas = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(canal, (
      chamada,
    ) async {
      chamadas.add(chamada);
      return 'ok';
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        canal,
        null,
      ),
    );
    final p = _palavra(80);
    await abrirApp(tester, tela: _pagina(p));
    final botao = _na(find.byTooltip('Compartilhar'));
    expect(tester.getSize(botao).shortestSide, greaterThanOrEqualTo(48));
    await tester.tap(botao);
    await tester.pumpAndSettle();
    expect(chamadas, isEmpty);
    await tester.tap(find.text('Só o texto'));
    await tester.pumpAndSettle();
    expect(chamadas.single.method, 'share');
    expect((chamadas.single.arguments as Map)['text'], textoCompartilhado(p));
  });

  for (final (nome, id) in [
    ('Por dentro da gente', 'sentimentos'),
    ('Latim', 'latim'),
  ]) {
    testWidgets('"$nome" abre T8', (tester) async {
      await abrirApp(tester, tela: _pagina(_palavra(31)));
      await _irAoFim(tester);
      await tester.tap(_na(find.text(nome)));
      await tester.pumpAndSettle();
      final tela = tester.widget<CategoriaTela>(find.byType(CategoriaTela));
      expect(tela.categoria.id, id);
    });
  }

  testWidgets('leitor de tela: número comum, título e botões', (tester) async {
    final leitor = tester.ensureSemantics();
    await abrirApp(tester, tela: _pagina(_palavra(31)));
    expect(find.bySemanticsLabel('31'), findsOneWidget);
    expect(find.bySemanticsLabel('XXXI'), findsNothing);
    expect(
      tester.getSemantics(_na(find.text('saudade'))),
      isSemantics(label: 'saudade', isHeader: true),
    );
    expect(
      tester.getSemantics(_na(find.text('Favoritar'))),
      isSemantics(
        label: 'Favoritar',
        isButton: true,
        hasTapAction: true,
        hasToggledState: true,
        isToggled: false,
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Compartilhar')),
      isSemantics(
        label: 'Compartilhar',
        tooltip: '',
        isButton: true,
        hasTapAction: true,
      ),
    );
    leitor.dispose();
  });

  for (final id in [31, 80, 141]) {
    testWidgets('palavra $id a 200% em tela pequena', (tester) async {
      final p = _palavra(id);
      final estado = await criarEstado();
      estado.alternarFavorita(p);
      await abrirApp(
        tester,
        estado: estado,
        tela: _pagina(p),
        tamanho: _pequena,
        escalaTexto: 2,
      );
      expect(tester.takeException(), isNull);
      expect(_na(find.text('Favoritada')), findsOneWidget);
      expect(
        tester.getRect(_na(find.text(p.palavra))).right,
        lessThanOrEqualTo(296),
      );
      final capsula = tester.getRect(_acoes);
      expect(capsula.left, greaterThanOrEqualTo(24));
      expect(capsula.right, 296);

      await _irAoFim(tester);
      expect(tester.takeException(), isNull);
      for (final ponto in _na(find.byType(Interponto)).evaluate()) {
        expect(
          tester.getRect(find.byWidget(ponto.widget)).left,
          greaterThan(24),
        );
      }
      for (final link in _na(find.byType(TextButton)).evaluate()) {
        final area = tester.getRect(find.byWidget(link.widget));
        expect(area.right, lessThanOrEqualTo(296));
        expect(area.bottom, lessThan(tester.getRect(_acoes).top));
      }
    });
  }
}
