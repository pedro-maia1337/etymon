import 'package:etymon/componentes/bloco_tema.dart';
import 'package:etymon/componentes/campo.dart';
import 'package:etymon/componentes/linha_origem.dart';
import 'package:etymon/design/cores.dart';
import 'package:etymon/estado/estado_app.dart';
import 'package:etymon/telas/categoria_tela.dart';
import 'package:etymon/telas/categorias_tela.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoio.dart';

/// Alta o bastante para a página inteira aparecer sem rolar.
const inteira = Size(390, 2400);

Future<EstadoApp> abrirCategorias(
  WidgetTester tester, {
  Size tamanho = inteira,
  double escalaTexto = 1,
  Brightness brilho = Brightness.light,
}) async {
  final estado = await criarEstado();
  estado.irPara(Aba.categorias);
  return abrirApp(
    tester,
    estado: estado,
    tamanho: tamanho,
    escalaTexto: escalaTexto,
    brilho: brilho,
  );
}

void main() {
  setUpAll(carregarFontes);

  testWidgets('mostra os 11 temas com a quantidade, na ordem', (tester) async {
    await abrirCategorias(tester);
    final blocos = tester.widgetList<BlocoTema>(find.byType(BlocoTema));
    expect(
      [for (final b in blocos) (b.categoria.nome, b.quantidade)],
      [
        ('À mesa', 30),
        ('Da cabeça aos pés', 30),
        ('Céu, mar e bicho', 30),
        ('Coisas de casa', 30),
        ('Pé na estrada', 30),
        ('O passar dos dias', 30),
        ('Por dentro da gente', 30),
        ('Deuses e assombros', 30),
        ('Verso e prosa', 30),
        ('Ideias e descobertas', 30),
        ('Vida em comum', 30),
      ],
    );
    for (final b in blocos) {
      expect(
        find.descendant(
          of: find.byWidget(b),
          matching: find.text('${b.quantidade}'),
        ),
        findsOneWidget,
      );
    }
  });

  testWidgets('mostra as 8 origens, sem quantidade', (tester) async {
    await abrirCategorias(tester);
    final textos = tester.widgetList<Text>(
      find.descendant(
        of: find.byType(LinhaOrigem),
        matching: find.byType(Text),
      ),
    );
    expect(
      [for (final t in textos) t.data],
      [
        'Latim',
        'Grego',
        'Árabe',
        'Outras línguas europeias',
        'Indígenas das Américas',
        'Africanas',
        'Asiáticas e hebraico',
        'Lugares e origem incerta',
      ],
    );
  });

  testWidgets('origem sem palavra liberada não aparece', (tester) async {
    final estado = await criarEstado(outroConteudo: semAfricanas());
    estado.irPara(Aba.categorias);
    await abrirApp(tester, estado: estado, tamanho: inteira);
    expect(find.byType(LinhaOrigem), findsNWidgets(7));
    expect(find.text('Africanas'), findsNothing);
  });

  testWidgets('mede os blocos e as linhas como na bíblia', (tester) async {
    await abrirCategorias(tester);
    final blocos = find.byType(BlocoTema);
    expect(tester.getSize(blocos.first), const Size(342, 218));
    for (var i = 1; i < 11; i++) {
      expect(tester.getSize(blocos.at(i)), const Size(165, 218));
    }
    expect(
      tester.getTopLeft(blocos.at(2)) - tester.getTopRight(blocos.at(1)),
      const Offset(12, 0),
    );
    expect(tester.getSize(find.byType(LinhaOrigem).first).height, 56);
  });

  test('o tom segue a posição na lista completa', () {
    const e = TomBloco.escuro, v = TomBloco.verde, c = TomBloco.claro;
    expect(
      [for (var i = 0; i < 11; i++) TomBloco.daPosicao(i)],
      [e, v, c, c, e, v, c, c, v, e, c],
    );
  });

  testWidgets('o leitor de tela ouve o nome e a quantidade', (tester) async {
    final semantica = tester.ensureSemantics();
    await abrirCategorias(tester);
    expect(
      tester.getSemantics(find.bySemanticsLabel('À mesa, 30 palavras')),
      isSemantics(isButton: true, hasTapAction: true),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Latim')),
      isSemantics(isButton: true, hasTapAction: true),
    );
    semantica.dispose();
  });

  testWidgets('tema e origem abrem T8 com a categoria certa', (tester) async {
    await abrirCategorias(tester);
    for (final (alvo, id) in [
      (find.byType(BlocoTema).at(6), 'sentimentos'),
      (find.byType(LinhaOrigem).at(2), 'arabe'),
    ]) {
      await tester.tap(alvo);
      await tester.pumpAndSettle();
      final tela = tester.widget<CategoriaTela>(find.byType(CategoriaTela));
      expect(tela.categoria.id, id);
      Navigator.of(tester.element(find.byType(CategoriaTela))).pop();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('a barra de status fica sobre o verde ao rolar', (tester) async {
    tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
    await abrirCategorias(tester, tamanho: const Size(390, 844));
    final tela = find.byType(CategoriasTela);
    final lista = find.descendant(of: tela, matching: find.byType(ListView));
    final tira = find.descendant(of: tela, matching: find.byType(Campo)).first;
    final titulo = find.descendant(of: tela, matching: find.text('Categorias'));
    expect(tester.getTopLeft(titulo).dy, 47 + 17);

    await tester.drag(lista, const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(titulo.hitTestable(), findsNothing);
    expect(tester.getRect(tira), const Rect.fromLTWH(0, 0, 390, 47));
    expect(tester.getTopLeft(lista).dy, 47);
    final cor = find.descendant(of: tira, matching: find.byType(ColoredBox));
    expect(tester.widget<ColoredBox>(cor).color, Cores.claro.campo);
  });

  for (final brilho in Brightness.values) {
    testWidgets('cabe em 320 × 568 a 200%, ${brilho.name}', (tester) async {
      await abrirCategorias(
        tester,
        tamanho: const Size(320, 568),
        escalaTexto: 2,
        brilho: brilho,
      );
      final lista = find.descendant(
        of: find.byType(CategoriasTela),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.text('Lugares e origem incerta'),
        200,
        scrollable: lista,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Lugares e origem incerta'));
      await tester.pumpAndSettle();
      expect(find.byType(CategoriaTela), findsOneWidget);
    });
  }

  for (final (largura, escala) in [(320.0, 1.0), (320.0, 2.0), (390.0, 2.0)]) {
    testWidgets('não parte palavras em $largura a $escala', (tester) async {
      await abrirCategorias(
        tester,
        tamanho: Size(largura, 6000),
        escalaTexto: escala,
      );
      final blocos = find.byType(BlocoTema);
      expect(blocos, findsNWidgets(11));
      for (var i = 1; i < 11; i += 2) {
        expect(
          tester.getSize(blocos.at(i)).height,
          tester.getSize(blocos.at(i + 1)).height,
        );
      }
      final paragrafos = tester.renderObjectList<RenderParagraph>(
        find.descendant(
          of: find.byType(CategoriasTela),
          matching: find.byType(RichText),
        ),
      );
      for (final p in paragrafos) {
        final texto = p.text.toPlainText();
        for (final m in RegExp(r'\S+').allMatches(texto)) {
          final linhas = {
            for (final caixa in p.getBoxesForSelection(
              TextSelection(baseOffset: m.start, extentOffset: m.end),
            ))
              caixa.top.round(),
          };
          expect(linhas, hasLength(1), reason: '"$texto" partiu');
        }
      }
    });
  }
}
