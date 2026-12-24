import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../design/caminho.dart';
import '../design/desenhos.dart';
import '../design/tipografia.dart';

/// Como a letra está em um instante, enquanto se forma ou se desfaz.
class Inscricao {
  const Inscricao(this.engrossado, {this.letra});

  /// Parte da espessura final em cada ponto da largura, de 0 a 1.
  final double Function(double x) engrossado;

  /// No lugar da inicial da palavra, se houver.
  final String? letra;

  /// Os sulcos engrossam da esquerda para a direita, com [t] de 0 a 1.
  static double revelar(double t, double x) =>
      Curves.easeOutCubic.transform(((t - x * .5) / .5).clamp(0.0, 1.0));

  /// Passa por [letras], uma de cada vez, e para na última.
  static Inscricao folhear(double t, List<String> letras) {
    final i = math.min((t * letras.length).floor(), letras.length - 1);
    final parte = t * letras.length - i;
    final cheia = i == letras.length - 1
        ? math.min(1.0, parte * 1.2)
        : math.sin(math.pi * parte);
    return Inscricao((_) => cheia, letra: letras[i]);
  }
}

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
       inscricao = null,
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
    this.inscricao,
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
       inscricao = null,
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

  /// Muda a letra sem reconstruir a tela. Nulo: a letra está pronta.
  final ValueListenable<Inscricao>? inscricao;

  /// Desenha fora da árvore de widgets, como na imagem compartilhada.
  void pintar(Canvas canvas, Size size) =>
      _CanelurasPainter(this).paint(canvas, size);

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

/// Quanto a maiúscula passa da linha de base, para cima e para baixo, em partes
/// do corpo da EB Garamond. As que não estão aqui cabem no valor comum.
(double, double) _alcance(String letra) => switch (letra) {
  'A' => (.686, .005),
  'J' => (.653, .2),
  'Q' => (.664, .248),
  'T' => (.694, .005),
  'Z' => (.676, .005),
  _ => (.664, .023),
};

class _CanelurasPainter extends CustomPainter {
  _CanelurasPainter(this.dados) : super(repaint: dados.inscricao);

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
    final inscricao = dados.inscricao?.value;
    final barras = Path();
    for (var i = 0; i < sulcos; i++) {
      final inicio = borda(i);
      final fim = borda(i + 1);
      final centro = (inicio + fim) / 2;
      final largura =
          (fim - inicio) *
          dados.engrossado *
          (inscricao?.engrossado(i / sulcos) ?? 1);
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
      _letra(canvas, size, inscricao?.letra ?? inicialInscrita(palavra));
    } else {
      _figura(canvas, size, lerCaminho(figuras[dados.figura]!));
    }
    canvas.restore();
  }

  void _letra(Canvas canvas, Size size, String letra) {
    // A letra inteira cabe na faixa, com a cauda do Q e do J.
    final (acima, abaixo) = _alcance(letra);
    final corpo = math.min(
      dados.alturaLetra / .65,
      size.height / (acima + abaixo),
    );
    final linha = math.max(
      acima * corpo,
      math.min(
        (size.height + dados.alturaLetra) / 2,
        size.height - abaixo * corpo,
      ),
    );
    final texto = TextPainter(
      text: TextSpan(
        text: letra,
        style: TextStyle(
          fontFamily: Tipografia.garamond,
          fontSize: corpo,
          color: dados.cor,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final base = texto.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    texto
      ..paint(canvas, Offset((size.width - texto.width) / 2, linha - base))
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
        a.inscricao != dados.inscricao ||
        a.cor != dados.cor;
  }
}
