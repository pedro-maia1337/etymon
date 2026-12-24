import 'dart:io';
import 'dart:ui' as ui;

import 'package:etymon/app.dart';
import 'package:etymon/dados/conteudo.dart';
import 'package:etymon/estado/estado_app.dart';
import 'package:etymon/navegacao.dart';
import 'package:etymon/servicos/notificacoes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

final conteudo = Conteudo.ler(File('palavras.json').readAsStringSync());

/// O conteúdo real sem uma das origens, para testar a categoria vazia.
Conteudo semAfricanas() => Conteudo(
  palavras: [
    for (final p in conteudo.palavras)
      if (p.grupoOrigem != 'africanas') p,
  ],
  temas: conteudo.temas,
  origens: conteudo.origens,
);

/// Dia simulado da seção 10 da bíblia: a palavra do dia é saudade.
final estreia = DateTime(2026, 12, 24, 10);

/// Chame em `setUpAll`: sem as fontes do app, as medidas não valem.
Future<void> carregarFontes() async {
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
}

Future<EstadoApp> criarEstado({
  Map<String, Object> guardado = const {'boasVindasVistas': true},
  DateTime Function()? relogio,
  Notificacoes notificacoes = const SemNotificacoes(),
  Conteudo? outroConteudo,
}) async {
  SharedPreferences.setMockInitialValues(guardado);
  return EstadoApp(
    conteudo: outroConteudo ?? conteudo,
    preferencias: await SharedPreferences.getInstance(),
    notificacoes: notificacoes,
    relogio: relogio ?? () => estreia,
  );
}

/// Lado nativo dos widgets. Com [aceita] nulo, o pedido do sistema não existe.
void simularWidget(WidgetTester tester, {bool? aceita}) {
  const canal = MethodChannel('etymon/widget');
  final mensageiro = tester.binding.defaultBinaryMessenger;
  mensageiro.setMockMethodCallHandler(
    canal,
    (_) async => aceita ?? (throw MissingPluginException()),
  );
  addTearDown(() => mensageiro.setMockMethodCallHandler(canal, null));
}

/// Abre o app inteiro em [tamanho]. Com [tela], ela é aberta por cima, como
/// uma rota comum.
Future<EstadoApp> abrirApp(
  WidgetTester tester, {
  EstadoApp? estado,
  Widget? tela,
  Size tamanho = const Size(390, 844),
  double escalaTexto = 1,
  Brightness brilho = Brightness.light,
  bool? pedidoWidget,
}) async {
  simularWidget(tester, aceita: pedidoWidget);
  tester.view
    ..physicalSize = tamanho
    ..devicePixelRatio = 1;
  tester.platformDispatcher
    ..textScaleFactorTestValue = escalaTexto
    ..platformBrightnessTestValue = brilho;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);

  final usado = estado ?? await criarEstado();
  await tester.pumpWidget(EtymonApp(estado: usado));
  if (tela != null) {
    navegador.currentState!.push(MaterialPageRoute<void>(builder: (_) => tela));
  }
  await tester.pumpAndSettle();
  return usado;
}

/// Cor pintada atrás da barra de status, perto do canto esquerdo.
Future<Color> corNoAlto(WidgetTester tester) async {
  final raiz = find.byType(MaterialApp).evaluate().single;
  final bytes = await tester.runAsync(() async {
    final imagem = await captureImage(raiz);
    return (await imagem.toByteData())!;
  });
  final largura = tester.view.physicalSize.width.toInt();
  final i = (10 * largura + 4) * 4;
  return Color.fromARGB(
    bytes!.getUint8(i + 3),
    bytes.getUint8(i),
    bytes.getUint8(i + 1),
    bytes.getUint8(i + 2),
  );
}

/// Salva o que está na tela em `build/telas/[nome].png`, para conferir com a
/// referência visual. Não é um teste.
Future<void> fotografar(WidgetTester tester, String nome) async {
  final raiz = find.byType(MaterialApp).evaluate().single;
  await tester.runAsync(() async {
    final imagem = await captureImage(raiz);
    final bytes = await imagem.toByteData(format: ui.ImageByteFormat.png);
    File('build/telas/$nome.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}
