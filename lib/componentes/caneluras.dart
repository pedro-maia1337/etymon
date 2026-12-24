import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../design/tipografia.dart';

/// Caneluras com a letra inscrita (seção 9.2 da bíblia).
///
/// Os sulcos se fecham nas bordas, como em um fuste visto de frente, e a letra
/// aparece só onde eles engrossam. É decoração: o leitor de tela a ignora.
class Caneluras extends StatelessWidget {
  const Caneluras({
    super.key,
    required this.palavra,
    required this.sulcos,
    required this.altura,
    required this.alturaLetra,
    required this.cor,
  });

  final String palavra;
  final int sulcos;
  final double altura;
  final double alturaLetra;
  final Color cor;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size(double.infinity, altura),
      painter: _CanelurasPainter(
        letra: inicialInscrita(palavra),
        sulcos: sulcos,
        alturaLetra: alturaLetra,
        cor: cor,
      ),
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
  const _CanelurasPainter({
    required this.letra,
    required this.sulcos,
    required this.alturaLetra,
    required this.cor,
  });

  final String letra;
  final int sulcos;
  final double alturaLetra;
  final Color cor;

  static const _abertura = 77 * math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    final raio = size.width / 2 / math.sin(_abertura);
    double borda(int i) =>
        size.width / 2 +
        raio * math.sin(-_abertura + 2 * _abertura * i / sulcos);

    final fio = Paint()
      ..color = cor.withValues(alpha: .32)
      ..strokeWidth = 1;
    final barras = Path();
    for (var i = 0; i < sulcos; i++) {
      final inicio = borda(i);
      final fim = borda(i + 1);
      final centro = (inicio + fim) / 2;
      final largura = (fim - inicio) * .62;
      canvas.drawLine(Offset(centro, 0), Offset(centro, size.height), fio);
      barras.addRect(
        Rect.fromLTWH(centro - largura / 2, 0, largura, size.height),
      );
    }

    final texto = TextPainter(
      text: TextSpan(
        text: letra,
        style: TextStyle(
          fontFamily: Tipografia.garamond,
          fontSize: alturaLetra / .65,
          color: cor,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final base = texto.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    canvas
      ..save()
      ..clipPath(barras);
    texto.paint(
      canvas,
      Offset(
        (size.width - texto.width) / 2,
        (size.height + alturaLetra) / 2 - base,
      ),
    );
    canvas.restore();
    texto.dispose();
  }

  @override
  bool shouldRepaint(_CanelurasPainter antigo) =>
      antigo.letra != letra ||
      antigo.sulcos != sulcos ||
      antigo.alturaLetra != alturaLetra ||
      antigo.cor != cor;
}
