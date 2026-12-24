import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../dados/conteudo.dart';
import '../dados/formatos.dart';
import '../design/cores.dart';
import '../design/tipografia.dart';
import '../navegacao.dart';
import 'caneluras.dart';

/// Tons dos blocos: só dão ritmo, não identificam a categoria.
enum TomBloco {
  escuro,
  verde,
  claro;

  static const _ordem = [
    escuro, verde, claro, claro, escuro, verde, //
    claro, claro, verde, escuro, claro,
  ];

  /// [posicao] do tema na lista completa, inclusive os ocultos.
  static TomBloco daPosicao(int posicao) => _ordem[posicao % _ordem.length];

  ({Color fundo, Color texto, Color figura}) cores(Cores cores) =>
      switch (this) {
        escuro => (
          fundo: cores.blocoEscuro,
          texto: cores.sobreBlocoEscuro,
          figura: cores.figuraBlocoEscuro,
        ),
        verde => (
          fundo: cores.campo,
          texto: cores.sobreCampo,
          figura: cores.pastelNoCampo,
        ),
        claro => (
          fundo: cores.blocoClaro,
          texto: cores.texto,
          figura: cores.verde,
        ),
      };
}

/// C13 Item de categoria, de tema. O toque abre T8.
class BlocoTema extends StatelessWidget {
  const BlocoTema({
    super.key,
    required this.categoria,
    required this.quantidade,
    required this.tom,
    required this.coluna,
    this.largo = false,
  });

  static const intervalo = 12.0;

  final Categoria categoria;
  final int quantidade;
  final TomBloco tom;

  /// Largura de uma das duas colunas da grade.
  final double coluna;

  /// Ocupa as duas colunas, com a figura sobre a da direita.
  final bool largo;

  @override
  Widget build(BuildContext context) {
    final (:fundo, :texto, :figura) = tom.cores(Cores.de(context));
    final largura = largo ? coluna * 2 + intervalo : coluna;
    final folga = largo ? 18.0 : 12.0;
    return Semantics(
      button: true,
      child: Material(
        color: fundo,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          highlightColor: figura.withValues(alpha: .24),
          splashColor: Colors.transparent,
          onTap: () => abrirCategoria(context, categoria),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Caneluras.figura(
                figura: categoria.id,
                sulcos: largo ? 71 : 35,
                altura: 140,
                areaFigura: const Size(104, 92),
                centroX: largo ? largura - coluna / 2 : null,
                cor: figura,
              ),
              Container(
                constraints: const BoxConstraints(minHeight: 78),
                padding: EdgeInsets.fromLTRB(16, folga, 12, largo ? 18 : 12),
                child: _Nome(
                  categoria.nome,
                  quantidade: quantidade,
                  largura: largura - 28,
                  estilo: Tipografia.item.copyWith(
                    fontSize: largo ? 32 : 24,
                    height: largo ? 36 / 32 : 26 / 24,
                    color: texto,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Nome com a quantidade sobrescrita. Diminui só o bastante para a palavra
/// mais longa não se partir.
class _Nome extends StatelessWidget {
  const _Nome(
    this.nome, {
    required this.quantidade,
    required this.largura,
    required this.estilo,
  });

  static const _recuo = 5.0;

  final String nome;
  final int quantidade;
  final double largura;
  final TextStyle estilo;

  @override
  Widget build(BuildContext context) {
    final estiloNumero = Tipografia.meta.copyWith(
      height: 1,
      fontWeight: FontWeight.w500,
      color: estilo.color,
    );
    final palavras = nome.split(' ');
    final maior = [
      for (final p in palavras.take(palavras.length - 1)) _medir(p, estilo),
      _medir(palavras.last, estilo) +
          _recuo +
          _medir('$quantidade', estiloNumero),
    ].reduce(math.max);
    final pedida =
        MediaQuery.textScalerOf(context).scale(estilo.fontSize!) /
        estilo.fontSize!;
    // 1 px de folga para o arredondamento das medidas.
    final escala = math.min(pedida, (largura - 1) / maior);

    return Text.rich(
      TextSpan(
        children: [
          for (final p in palavras.take(palavras.length - 1))
            TextSpan(text: '$p '),
          // A última palavra e a quantidade nunca se separam.
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            // O WidgetSpan já aplica a escala do texto.
            child: MediaQuery.withNoTextScaling(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                spacing: _recuo,
                children: [
                  Text(palavras.last, style: estilo),
                  Transform.translate(
                    offset: const Offset(0, -8),
                    child: Text('$quantidade', style: estiloNumero),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      style: estilo,
      textScaler: TextScaler.linear(escala),
      semanticsLabel: '$nome, ${quantidadePalavras(quantidade)}',
    );
  }

  static double _medir(String texto, TextStyle estilo) {
    final pintor = TextPainter(
      text: TextSpan(text: texto, style: estilo),
      textDirection: TextDirection.ltr,
    )..layout();
    final largura = pintor.width;
    pintor.dispose();
    return largura;
  }
}
