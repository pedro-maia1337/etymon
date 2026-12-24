import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../dados/palavra.dart';
import '../design/cores.dart';
import '../design/tipografia.dart';
import '../nome.dart';
import 'caneluras.dart';

enum FormatoCartao {
  vertical('Vertical', 1920),
  quadrado('Quadrado', 1080);

  const FormatoCartao(this.nome, this.altura);

  static const largura = 1080;

  final String nome;

  /// Em pixels da imagem.
  final int altura;
}

/// A imagem compartilhada (seção 9.9.2 da bíblia), igual nos dois temas. Serve
/// à prévia e ao arquivo: é desenhada em 390 de largura e ampliada.
class CartaoPainter extends CustomPainter {
  const CartaoPainter(this.palavra, this.formato);

  final Palavra palavra;
  final FormatoCartao formato;

  static const _largura = 390.0;
  static const _margem = 33.0;

  @override
  void paint(Canvas canvas, Size size) {
    const cores = Cores.claro;
    final escala = size.width / _largura;
    final altura = size.height / escala;
    final vertical = formato == FormatoCartao.vertical;
    // Nos stories, o alto e a base ficam livres para os botões do aplicativo.
    final topo = vertical ? 90.0 : 0.0;
    final faixa = vertical ? 310.0 : 202.0;

    canvas
      ..save()
      ..scale(escala)
      ..drawRect(
        Rect.fromLTWH(0, 0, _largura, altura),
        Paint()..color = cores.campo,
      )
      ..save()
      ..translate(0, topo);
    Caneluras.letra(
      palavra: palavra.palavra,
      sulcos: 55,
      altura: faixa,
      alturaLetra: faixa * .9,
      cor: cores.pastelNoCampo,
    ).pintar(canvas, Size(_largura, faixa));
    canvas.restore();

    final maior = vertical ? 98.0 : 76.0;
    final base = topo + faixa + (vertical ? 100 : 78);
    final nome = Tipografia.palavra.copyWith(color: cores.sobreCampo);
    _escrever(
      canvas,
      palavra.palavra,
      nome.copyWith(fontSize: math.min(maior, _cabe(nome))),
      base,
    );
    _escrever(
      canvas,
      palavra.resumo,
      Tipografia.resumo.copyWith(
        fontSize: vertical ? 22 : 19,
        height: 1.25,
        color: cores.pastelNoCampo,
      ),
      base + (vertical ? 50 : 40),
    );
    _escrever(
      canvas,
      nomeDesenhado,
      Tipografia.leitura.copyWith(
        fontSize: vertical ? 19 : 16,
        color: cores.sobreCampo,
      ),
      altura - (vertical ? 86 : 20),
    );
    canvas.restore();
  }

  double _cabe(TextStyle estilo) =>
      estilo.fontSize! *
      (_largura - 2 * _margem - 1) /
      TextPainter.computeWidth(
        text: TextSpan(text: palavra.palavra, style: estilo),
        textDirection: TextDirection.ltr,
      );

  /// Com a primeira linha apoiada em [base].
  void _escrever(Canvas canvas, String texto, TextStyle estilo, double base) {
    final medidor = TextPainter(
      text: TextSpan(text: texto, style: estilo),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: _largura - 2 * _margem);
    medidor
      ..paint(
        canvas,
        Offset(
          _margem,
          base -
              medidor.computeDistanceToActualBaseline(TextBaseline.alphabetic),
        ),
      )
      ..dispose();
  }

  @override
  bool shouldRepaint(CartaoPainter antigo) =>
      antigo.palavra.id != palavra.id || antigo.formato != formato;
}

/// O cartão em PNG, no tamanho do [formato].
Future<Uint8List> gerarCartao(Palavra palavra, FormatoCartao formato) async {
  final gravador = ui.PictureRecorder();
  CartaoPainter(palavra, formato).paint(
    Canvas(gravador),
    Size(FormatoCartao.largura.toDouble(), formato.altura.toDouble()),
  );
  final desenho = gravador.endRecording();
  final imagem = await desenho.toImage(FormatoCartao.largura, formato.altura);
  desenho.dispose();
  final bytes = await imagem.toByteData(format: ui.ImageByteFormat.png);
  imagem.dispose();
  return bytes!.buffer.asUint8List();
}
