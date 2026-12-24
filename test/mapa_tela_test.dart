import 'dart:io';

import 'package:etymon/componentes/linha_origem.dart';
import 'package:etymon/componentes/linha_palavra.dart';
import 'package:etymon/componentes/mapa_origens.dart';
import 'package:etymon/dados/acervo.dart';
import 'package:etymon/dados/mapa.dart';
import 'package:etymon/estado/estado_app.dart';
import 'package:etymon/telas/categoria_tela.dart';
import 'package:etymon/telas/detalhe_tela.dart';
import 'package:etymon/telas/mapa_tela.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoio.dart';

Finder _na(Finder alvo) =>
    find.descendant(of: find.byType(MapaTela), matching: alvo);

final _mapa = _na(find.byType(MapaOrigens));

String? _escolhida(WidgetTester tester) =>
    tester.widget<MapaOrigens>(_mapa).escolhida;

Future<List<int>> _imagemDoMapa(WidgetTester tester) async {
  final mapa = find
      .descendant(of: _mapa, matching: find.byType(RepaintBoundary))
      .evaluate()
      .first;
  final bytes = await tester.runAsync(
    () async => (await (await captureImage(mapa)).toByteData())!,
  );
  return bytes!.buffer.asUint8List();
}

/// Toca em um ponto do mapa-múndi, em 390 de largura.
Future<void> _tocarEm(
  WidgetTester tester, {
  required double longitude,
  required double latitude,
}) async {
  final centro = tester.getCenter(_mapa);
  await tester.tapAt(
    centro +
        Offset(
          (longitude - vistaMundo.longitude) * vistaMundo.escala,
          (vistaMundo.latitude - latitude) * vistaMundo.escala * 1.2,
        ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(carregarFontes);

  group('dados do mapa', () {
    final terra = Terra.ler(File('assets/mapa.txt').readAsStringSync());
    bool ehTerra(double longitude, double latitude) {
      final t = terra.em(longitude);
      return [
        for (var i = 0; i < t.length; i += 2)
          latitude <= t[i] && latitude >= t[i + 1],
      ].contains(true);
    }

    test('terra e mar nos lugares certos', () {
      expect(ehTerra(-47.9, -15.8), isTrue, reason: 'Brasília');
      expect(ehTerra(12.5, 42), isTrue, reason: 'Roma');
      expect(ehTerra(139.6, 35.9), isTrue, reason: 'Japão');
      expect(ehTerra(-30, 0), isFalse, reason: 'Atlântico');
      expect(ehTerra(-140, -30), isFalse, reason: 'Pacífico');
      expect(terra.em(-200), isEmpty);
      expect(terra.em(180), isEmpty);
    });

    test('cada lugar cai na sua origem', () {
      for (final (lugar, longitude, latitude, id) in [
        ('Roma', 12.5, 41.9, 'latim'),
        ('Atenas', 23.7, 38.0, 'grego'),
        ('Meca', 39.8, 21.4, 'arabe'),
        ('Paris', 2.3, 48.9, 'europeias'),
        ('Lisboa', -9.1, 38.7, 'europeias'),
        ('Brasília', -47.9, -15.8, 'indigenas'),
        ('Luanda', 13.2, -8.8, 'africanas'),
        ('Tóquio', 139.7, 35.7, 'asiaticas'),
      ]) {
        expect(origemNoPonto(longitude, latitude), id, reason: lugar);
      }
      expect(origemNoPonto(-140, -30), isNull);
    });

    test('toda origem com região tem palavras e vista', () {
      final ids = {for (final o in conteudo.origens) o.id};
      expect(ids.difference(vistas.keys.toSet()), {'outras'});
    });
  });

  testWidgets('T7 mostra o mapa, e o link e o toque abrem T10', (tester) async {
    final estado = await criarEstado();
    estado.irPara(Aba.categorias);
    await abrirApp(tester, estado: estado, tamanho: const Size(390, 2700));
    final mapa = tester.getRect(find.byType(MapaOrigens));
    expect(mapa.size, const Size(390, 210));
    for (final alvo in [find.text('Abrir o mapa'), find.byType(MapaOrigens)]) {
      await tester.tap(alvo);
      await tester.pumpAndSettle();
      expect(find.byType(MapaTela), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(MapaTela), findsNothing);
    }
  });

  testWidgets('lista as origens com a quantidade', (tester) async {
    await abrirApp(tester, tela: const MapaTela());
    expect(_na(find.text('Origens')), findsOneWidget);
    expect(tester.getSize(_mapa), const Size(390, 280));
    final linhas = tester.widgetList<LinhaOrigem>(
      _na(find.byType(LinhaOrigem)),
    );
    expect(
      [for (final l in linhas) (l.categoria.id, l.quantidade)],
      [
        ('latim', 133),
        ('grego', 78),
        ('arabe', 15),
        ('europeias', 41),
        ('indigenas', 18),
        ('africanas', 15),
        ('asiaticas', 17),
        ('outras', 13),
      ],
    );
  });

  testWidgets('escolher uma origem, e voltar desfaz antes de sair', (
    tester,
  ) async {
    await abrirApp(tester, tela: const MapaTela());
    final topo = tester.getTopLeft(_mapa);
    await tester.tap(_na(find.text('Grego')));
    await tester.pumpAndSettle();
    expect(_escolhida(tester), 'grego');
    expect(tester.getTopLeft(_mapa), topo);
    expect(_na(find.text('78 palavras')), findsOneWidget);
    final acervo = Acervo(conteudo, estreia);
    final grego = acervo.origens.firstWhere((o) => o.id == 'grego');
    expect([
      for (final l in tester.widgetList<LinhaPalavra>(
        _na(find.byType(LinhaPalavra)),
      ))
        l.palavra,
    ], acervo.daCategoria(grego).take(3));

    await tester.tap(_na(find.byTooltip('Voltar')));
    await tester.pumpAndSettle();
    expect(_escolhida(tester), isNull);
    expect(_na(find.text('Origens')), findsOneWidget);
    await tester.tap(_na(find.byTooltip('Voltar')));
    await tester.pumpAndSettle();
    expect(find.byType(MapaTela), findsNothing);
  });

  testWidgets('tocar na região escolhe a origem; no mar, nada', (tester) async {
    await abrirApp(tester, tela: const MapaTela());
    await _tocarEm(tester, longitude: -110, latitude: -45);
    expect(_escolhida(tester), isNull);
    await _tocarEm(tester, longitude: -47.9, latitude: -15.8);
    expect(_escolhida(tester), 'indigenas');
  });

  testWidgets('abre T5 e T8, e volta com a mesma origem', (tester) async {
    await abrirApp(tester, tela: const MapaTela());
    await tester.tap(_na(find.text('Árabe')));
    await tester.pumpAndSettle();
    await tester.tap(_na(find.byType(LinhaPalavra)).first);
    await tester.pumpAndSettle();
    expect(find.byType(DetalheTela), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(_na(find.text('Ver as 15 palavras')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<CategoriaTela>(find.byType(CategoriaTela)).categoria.id,
      'arabe',
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(_escolhida(tester), 'arabe');
  });

  testWidgets('origem sem palavra liberada não entra no mapa', (tester) async {
    await abrirApp(
      tester,
      estado: await criarEstado(outroConteudo: semAfricanas()),
      tela: const MapaTela(),
    );
    expect(_na(find.text('Africanas')), findsNothing);
    expect(
      tester.widget<MapaOrigens>(_mapa).quantidades,
      isNot(contains('africanas')),
    );
    await _tocarEm(tester, longitude: 20, latitude: -10);
    expect(_escolhida(tester), isNull);
  });

  testWidgets('com movimento reduzido, o mapa já chega aproximado', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    await abrirApp(tester, tela: const MapaTela());
    tester.widget<LinhaOrigem>(_na(find.byType(LinhaOrigem)).first).aoTocar!();
    await tester.pump();
    expect(_escolhida(tester), 'latim');
    final logo = await _imagemDoMapa(tester);
    await tester.pumpAndSettle();
    expect(await _imagemDoMapa(tester), logo);
  });

  testWidgets('todas as origens cabem em 320 × 568 a 200%', (tester) async {
    await abrirApp(
      tester,
      tela: const MapaTela(),
      tamanho: const Size(320, 568),
      escalaTexto: 2,
    );
    for (final origem in conteudo.origens) {
      final linha = _na(find.widgetWithText(LinhaOrigem, origem.nome));
      await tester.ensureVisible(linha);
      await tester.pumpAndSettle();
      await tester.tap(linha);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: origem.nome);
      final titulo = tester.getRect(_na(find.text(origem.nome)));
      expect(titulo.right, lessThanOrEqualTo(320), reason: origem.nome);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('leitor de tela: linhas com nome e quantidade', (tester) async {
    final leitor = tester.ensureSemantics();
    await abrirApp(tester, tela: const MapaTela());
    expect(
      tester.getSemantics(_na(find.text('Latim'))),
      isSemantics(
        label: 'Latim\n133 palavras',
        isButton: true,
        hasTapAction: true,
      ),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    leitor.dispose();
  });
}
