import 'dart:io';
import 'dart:ui' as ui;

import 'package:etymon/componentes/cartao.dart';
import 'package:etymon/dados/palavra.dart';
import 'package:etymon/design/cores.dart';
import 'package:etymon/servicos/compartilhar.dart';
import 'package:etymon/telas/detalhe_tela.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoio.dart';

Palavra _palavra(String nome) =>
    conteudo.palavras.firstWhere((p) => p.palavra == nome);

Future<void> _abrirFolha(
  WidgetTester tester, {
  Size tamanho = const Size(390, 844),
  double escalaTexto = 1,
}) async {
  await abrirApp(
    tester,
    tela: DetalheTela(palavra: _palavra('fado')),
    tamanho: tamanho,
    escalaTexto: escalaTexto,
  );
  // Em tela pequena, C5 começa abaixo da dobra.
  await tester.drag(
    find.byType(SingleChildScrollView).last,
    const Offset(0, -300),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip('Compartilhar').last);
  await tester.pumpAndSettle();
}

FormatoCartao _formato(WidgetTester tester) => tester
    .widgetList<CustomPaint>(find.byType(CustomPaint))
    .map((c) => c.painter)
    .whereType<CartaoPainter>()
    .single
    .formato;

void main() {
  setUpAll(carregarFontes);

  test('nome do arquivo sem acentos', () {
    expect(nomeDaImagem(_palavra('metáfora')), 'etymon-metafora.png');
  });

  testWidgets('a imagem tem o tamanho certo e as cores do tema claro', (
    tester,
  ) async {
    await tester.runAsync(() async {
      for (final formato in FormatoCartao.values) {
        final png = await gerarCartao(_palavra('fado'), formato);
        final codec = await ui.instantiateImageCodec(png);
        final imagem = (await codec.getNextFrame()).image;
        expect((imagem.width, imagem.height), (1080, formato.altura));
        final bytes = (await imagem.toByteData())!;
        // Um ponto no canto de baixo, onde só há fundo.
        final i = ((formato.altura - 5) * 1080 + 5) * 4;
        expect(
          Color.fromARGB(
            255,
            bytes.getUint8(i),
            bytes.getUint8(i + 1),
            bytes.getUint8(i + 2),
          ),
          Cores.claro.campo,
        );
      }
    });
  });

  testWidgets('a folha abre na vertical e troca de formato no lugar', (
    tester,
  ) async {
    await _abrirFolha(tester);
    expect(_formato(tester), FormatoCartao.vertical);
    final botao = tester.getRect(find.text('Compartilhar imagem'));
    await tester.tap(find.text('Quadrado'));
    await tester.pumpAndSettle();
    expect(_formato(tester), FormatoCartao.quadrado);
    expect(tester.getRect(find.text('Compartilhar imagem')), botao);
  });

  testWidgets('"Compartilhar imagem" envia o PNG e fecha a folha', (
    tester,
  ) async {
    final pasta = Directory.systemTemp.createTempSync('etymon');
    addTearDown(() => pasta.deleteSync(recursive: true));
    const share = MethodChannel('dev.fluttercommunity.plus/share');
    const caminhos = MethodChannel('plugins.flutter.io/path_provider');
    final chamadas = <MethodCall>[];
    final mensageiro = tester.binding.defaultBinaryMessenger
      ..setMockMethodCallHandler(caminhos, (_) async => pasta.path)
      ..setMockMethodCallHandler(share, (chamada) async {
        chamadas.add(chamada);
        return 'ok';
      });
    addTearDown(() {
      mensageiro
        ..setMockMethodCallHandler(caminhos, null)
        ..setMockMethodCallHandler(share, null);
    });

    await _abrirFolha(tester);
    // A imagem é gerada fora do relógio simulado do teste.
    await tester.runAsync(() async {
      await tester.tap(find.text('Compartilhar imagem'));
      for (var i = 0; i < 100 && chamadas.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    });
    await tester.pumpAndSettle();
    final dados = chamadas.single.arguments as Map;
    expect(dados['mimeTypes'], ['image/png']);
    expect(dados['text'], isNull);
    final caminho = (dados['paths'] as List).single as String;
    expect(caminho, endsWith('etymon-fado.png'));
    expect(File(caminho).readAsBytesSync().take(4), [0x89, 0x50, 0x4E, 0x47]);
    expect(find.text('Compartilhar imagem'), findsNothing);
  });

  testWidgets('cabe em 320 × 568 a 200%, com rolagem', (tester) async {
    await _abrirFolha(tester, tamanho: const Size(320, 568), escalaTexto: 2);
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Só o texto'));
    await tester.pumpAndSettle();
    expect(find.text('Só o texto').hitTestable(), findsOneWidget);
  });

  testWidgets('leitor de tela: prévia, formatos e toques de 48', (
    tester,
  ) async {
    final leitor = tester.ensureSemantics();
    await _abrirFolha(tester);
    expect(find.bySemanticsLabel('Prévia da imagem com fado'), findsOneWidget);
    expect(
      tester.getSemantics(find.text('Vertical')),
      isSemantics(
        isButton: true,
        hasCheckedState: true,
        isChecked: true,
        isInMutuallyExclusiveGroup: true,
        hasTapAction: true,
      ),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    leitor.dispose();
  });
}
