import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../design/caminho.dart';
import '../design/desenhos.dart';
import '../design/tipografia.dart';

/// Caneluras (seção 9.2 da bíblia): sozinhas, com a letra inscrita ou com uma
/// figura no lugar da letra.
///
/// Os sulcos se fecham nas bordas, como em um fuste visto de frente, e a forma
/// aparece só onde eles engrossam. É decoração: o leitor de tela a ignora.
class Caneluras extends StatelessWidget {
  /// Só os fios, como na faixa de 24 das telas com título.
  const Caneluras.faixa({
    super.key,
    required this.cor,
    this.sulcos = 55,
    this.altura = 24,
  }) : palavra = null,
       figura = null,
       alturaLetra = 0,
       areaFigura = Size.zero,
       centroX = null,
       engrossado = .62,
       opacidadeFio = .55;

  /// Com a primeira letra de [palavra].
  const Caneluras.letra({
    super.key,
    required String this.palavra,
    required this.sulcos,
    required this.altura,
    required this.alturaLetra,
    required this.cor,
    this.engrossado = .62,
  }) : figura = null,
       areaFigura = Size.zero,
       centroX = null,
       opacidadeFio = .32;

  /// Com uma das `figuras`, que ocupa até [areaFigura]. [centroX] desloca o
  /// centro dela; por padrão, é o meio da faixa.
  const Caneluras.figura({
    super.key,
    required String this.figura,
    required this.sulcos,
    required this.altura,
    required this.areaFigura,
    required this.cor,
    this.centroX,
  }) : palavra = null,
       alturaLetra = 0,
       engrossado = .62,
       opacidadeFio = .32;

  final String? palavra;
  final String? figura;
  final int sulcos;
  final double altura;
  final double alturaLetra;
  final Size areaFigura;
  final double? centroX;
  final double opacidadeFio;

  /// Parte do sulco preenchida pela forma. Em tamanho pequeno, precisa de mais.
  final double engrossado;
  final Color cor;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size(double.infinity, altura),
      painter: _CanelurasPainter(this),
    ),
  );
}

/// Primeira letra da palavra, em maiúscula e sem acento.
String inicialInscrita(String palavra) {
  const comAcento = 'ÁÀÂÃÉÊÍÓÔÕÚÜÇ';
  const semAcento = 'AAAAEEIOOOUUC';
  final letra = palavra.substring(0, 1).toUpperCase();
  final i = comAcento.indexOf(letra);
  return i < 0 ? letra : semAcento[i];
}

class _CanelurasPainter extends CustomPainter {
  const _CanelurasPainter(this.dados);

  final Caneluras dados;

  static const _abertura = 77 * math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    final sulcos = dados.sulcos;
    final raio = size.width / 2 / math.sin(_abertura);
    double borda(int i) =>
        size.width / 2 +
        raio * math.sin(-_abertura + 2 * _abertura * i / sulcos);

    final fio = Paint()
      ..color = dados.cor.withValues(alpha: dados.opacidadeFio)
      ..strokeWidth = 1;
    final barras = Path();
    for (var i = 0; i < sulcos; i++) {
      final inicio = borda(i);
      final fim = borda(i + 1);
      final centro = (inicio + fim) / 2;
      final largura = (fim - inicio) * dados.engrossado;
      canvas.drawLine(Offset(centro, 0), Offset(centro, size.height), fio);
      barras.addRect(
        Rect.fromLTWH(centro - largura / 2, 0, largura, size.height),
      );
    }
    if (dados.palavra == null && dados.figura == null) return;

    canvas
      ..save()
      ..clipPath(barras);
    if (dados.palavra case final palavra?) {
      _letra(canvas, size, inicialInscrita(palavra));
    } else {
      _figura(canvas, size, lerCaminho(figuras[dados.figura]!));
    }
    canvas.restore();
  }

  void _letra(Canvas canvas, Size size, String letra) {
    final texto = TextPainter(
      text: TextSpan(
        text: letra,
        style: TextStyle(
          fontFamily: Tipografia.garamond,
          fontSize: dados.alturaLetra / .65,
          color: dados.cor,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final base = texto.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    texto
      ..paint(
        canvas,
        Offset(
          (size.width - texto.width) / 2,
          (size.height + dados.alturaLetra) / 2 - base,
        ),
      )
      ..dispose();
  }

  void _figura(Canvas canvas, Size size, Path caminho) {
    final contorno = caminho.getBounds();
    final escala = math.min(
      dados.areaFigura.width / contorno.width,
      dados.areaFigura.height / contorno.height,
    );
    canvas
      ..translate(dados.centroX ?? size.width / 2, size.height / 2)
      ..scale(escala)
      ..translate(-contorno.center.dx, -contorno.center.dy)
      ..drawPath(caminho, Paint()..color = dados.cor);
  }

  @override
  bool shouldRepaint(_CanelurasPainter antigo) {
    final a = antigo.dados;
    return a.palavra != dados.palavra ||
        a.figura != dados.figura ||
        a.sulcos != dados.sulcos ||
        a.alturaLetra != dados.alturaLetra ||
        a.areaFigura != dados.areaFigura ||
        a.centroX != dados.centroX ||
        a.engrossado != dados.engrossado ||
        a.cor != dados.cor;
  }
}
