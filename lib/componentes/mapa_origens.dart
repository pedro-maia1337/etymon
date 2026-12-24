import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../dados/mapa.dart';
import '../design/cores.dart';

/// O mundo desenhado com sulcos, mais grossos onde há mais palavras (D26). O
/// leitor de tela o ignora: as origens estão em lista logo abaixo.
class MapaOrigens extends StatefulWidget {
  const MapaOrigens({
    super.key,
    required this.quantidades,
    required this.altura,
    this.escolhida,
    this.aoTocar,
  });

  /// Palavras liberadas de cada origem, pelo `id`.
  final Map<String, int> quantidades;
  final double altura;

  /// `id` da origem em destaque. Nulo: o mundo com todas.
  final String? escolhida;

  /// Recebe a origem do ponto tocado, ou nulo se não houver nenhuma ali.
  final ValueChanged<String?>? aoTocar;

  @override
  State<MapaOrigens> createState() => _MapaOrigensState();
}

class _MapaOrigensState extends State<MapaOrigens>
    with SingleTickerProviderStateMixin {
  late final _voo = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 750),
    value: 1,
  );
  late final _curva = CurvedAnimation(
    parent: _voo,
    curve: Curves.easeInOutCubic,
  );
  late Vista _de = _para;
  Terra? _terra;

  Vista get _para => vistas[widget.escolhida] ?? vistaMundo;

  Vista get _agora => _entre(_de, _para, _curva.value);

  @override
  void initState() {
    super.initState();
    Terra.carregar().then((terra) {
      if (mounted) setState(() => _terra = terra);
    });
  }

  @override
  void didUpdateWidget(MapaOrigens antigo) {
    super.didUpdateWidget(antigo);
    if (antigo.escolhida == widget.escolhida) return;
    // Parte de onde o mapa está, mesmo no meio de outra aproximação.
    _de = _entre(_de, vistas[antigo.escolhida] ?? vistaMundo, _curva.value);
    if (MediaQuery.disableAnimationsOf(context)) {
      _voo.value = 1;
    } else {
      _voo.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _curva.dispose();
    _voo.dispose();
    super.dispose();
  }

  static Vista _entre(Vista a, Vista b, double t) => (
    longitude: lerpDouble(a.longitude, b.longitude, t)!,
    latitude: lerpDouble(a.latitude, b.latitude, t)!,
    escala: a.escala * math.pow(b.escala / a.escala, t),
  );

  void _tocar(TapUpDetails toque, double largura) {
    final vista = _agora;
    final escala = vista.escala * _MapaPainter.ajuste(largura);
    widget.aoTocar!(
      origemNoPonto(
        vista.longitude + (toque.localPosition.dx - largura / 2) / escala,
        vista.latitude -
            (toque.localPosition.dy - widget.altura / 2) /
                escala /
                _MapaPainter.estica,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: LayoutBuilder(
      builder: (context, limites) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: widget.aoTocar == null
            ? null
            : (toque) => _tocar(toque, limites.maxWidth),
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size(limites.maxWidth, widget.altura),
            painter: _MapaPainter(this, Cores.de(context).pastelNoCampo),
          ),
        ),
      ),
    ),
  );
}

class _MapaPainter extends CustomPainter {
  _MapaPainter(this.estado, this.cor)
    : terra = estado._terra,
      escolhida = estado.widget.escolhida,
      quantidades = estado.widget.quantidades,
      super(repaint: estado._voo);

  final _MapaOrigensState estado;
  final Color cor;
  final Terra? terra;
  final String? escolhida;
  final Map<String, int> quantidades;

  static const _sulcos = 111;
  static const _abertura = 77 * math.pi / 180;

  /// Um grau de latitude é um pouco mais alto que o de longitude é largo.
  static const estica = 1.2;

  /// As vistas foram desenhadas para 390 de largura.
  static double ajuste(double largura) => largura / 390;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final vista = estado._agora;
    final escala = vista.escala * ajuste(size.width);
    final raio = size.width / 2 / math.sin(_abertura);
    double borda(int i) =>
        size.width / 2 +
        raio * math.sin(-_abertura + 2 * _abertura * i / _sulcos);
    double altura(double latitude) =>
        size.height / 2 - (latitude - vista.latitude) * escala * estica;

    final maior = quantidades.values.fold(1, math.max);
    final fio = Paint()..color = cor.withValues(alpha: .16);
    final chao = Paint()..color = cor.withValues(alpha: .42);
    final cheio = Paint()..color = cor;

    for (var i = 0; i < _sulcos; i++) {
      final largura = borda(i + 1) - borda(i);
      final centro = (borda(i) + borda(i + 1)) / 2;
      final longitude = vista.longitude + (centro - size.width / 2) / escala;
      void barra(double norte, double sul, double parte, Paint tinta) {
        final topo = math.max(0.0, altura(norte));
        final base = math.min(size.height, altura(sul));
        if (base <= topo) return;
        canvas.drawRect(
          Rect.fromLTRB(
            centro - largura * parte / 2,
            topo,
            centro + largura * parte / 2,
            base,
          ),
          tinta,
        );
      }

      canvas.drawRect(Rect.fromLTWH(centro - .5, 0, 1, size.height), fio);
      final trechos = terra?.em(longitude) ?? const <double>[];
      for (var t = 0; t + 1 < trechos.length; t += 2) {
        final norte = trechos[t], sul = trechos[t + 1];
        barra(norte, sul, .3, chao);
        for (final MapEntry(key: id, value: quantas) in quantidades.entries) {
          if (escolhida != null && escolhida != id) continue;
          final faixa = faixaDaOrigem(id, longitude);
          if (faixa == null) continue;
          final ate = math.min(norte, faixa.norte);
          final desde = math.max(sul, faixa.sul);
          if (ate <= desde) continue;
          barra(
            ate,
            desde,
            escolhida == null ? .36 + .56 * math.sqrt(quantas / maior) : .78,
            cheio,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_MapaPainter antigo) =>
      antigo.terra != terra ||
      antigo.escolhida != escolhida ||
      antigo.cor != cor ||
      antigo.quantidades != quantidades;
}
