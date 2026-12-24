import 'package:flutter/material.dart';

import '../design/caminho.dart';

/// Ícone de linha com traço de 1,5 px (seção 9.7 da bíblia). Sem rótulo: quem
/// usa informa o nome ao leitor de tela.
class Icone extends StatelessWidget {
  const Icone(
    this.desenho, {
    super.key,
    required this.cor,
    this.tamanho = 24,
    this.cheio = false,
  });

  /// Um dos valores de `Icones` ou `iconesOrigem`.
  final String desenho;
  final Color cor;
  final double tamanho;
  final bool cheio;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(tamanho),
    painter: _IconePainter(desenho, cor, cheio),
  );
}

class _IconePainter extends CustomPainter {
  const _IconePainter(this.desenho, this.cor, this.cheio);

  final String desenho;
  final Color cor;
  final bool cheio;

  @override
  void paint(Canvas canvas, Size size) {
    final escala = size.width / 24;
    canvas.scale(escala);
    final caminho = lerCaminho(desenho);
    final tinta = Paint()
      ..color = cor
      ..strokeWidth = 1.5 / escala
      ..style = PaintingStyle.stroke;
    canvas.drawPath(caminho, tinta);
    if (cheio) canvas.drawPath(caminho, tinta..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(_IconePainter antigo) =>
      antigo.desenho != desenho || antigo.cor != cor || antigo.cheio != cheio;
}

/// Triângulo com a ponta para baixo, que separa dados e marca a aba ativa.
/// O leitor de tela o ignora.
class Interponto extends StatelessWidget {
  const Interponto({super.key, required this.cor, this.tamanho = 7});

  final Color cor;
  final double tamanho;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(tamanho), painter: _InterpontoPainter(cor));
}

class _InterpontoPainter extends CustomPainter {
  const _InterpontoPainter(this.cor);

  final Color cor;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height * .08)
        ..lineTo(size.width, size.height * .08)
        ..lineTo(size.width / 2, size.height * .95)
        ..close(),
      Paint()..color = cor,
    );
  }

  @override
  bool shouldRepaint(_InterpontoPainter antigo) => antigo.cor != cor;
}
