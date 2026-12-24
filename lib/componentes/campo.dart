import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../design/cores.dart';
import '../design/desenhos.dart';
import '../design/tipografia.dart';
import 'caneluras.dart';
import 'icone.dart';

/// Campo verde do alto das telas, por baixo da barra de status.
class Campo extends StatelessWidget {
  const Campo({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Cores.de(context).campo,
    child: Padding(
      padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
      child: child,
    ),
  );
}

/// Mantém o verde atrás da barra de status, que tem ícones claros, quando o
/// campo rola junto com [child].
class VerdeNoAlto extends StatelessWidget {
  const VerdeNoAlto({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      child,
      Positioned(
        top: 0,
        left: 0,
        right: 0,
        height: MediaQuery.paddingOf(context).top,
        child: ColoredBox(color: Cores.de(context).campo),
      ),
    ],
  );
}

/// Campo com título e a faixa de caneluras (T3, T4, T6 e T7).
class CampoTitulo extends StatelessWidget {
  const CampoTitulo({
    super.key,
    required this.titulo,
    this.comVoltar = false,
    this.abaixo,
  });

  final String titulo;
  final bool comVoltar;

  /// Conteúdo entre o título e a faixa, como a busca de T3.
  final Widget? abaixo;

  @override
  Widget build(BuildContext context) {
    final cores = Cores.de(context);
    return Campo(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (comVoltar) const BarraVoltar(),
          Padding(
            padding: comVoltar
                ? const EdgeInsets.fromLTRB(24, 8, 24, 25)
                : const EdgeInsets.fromLTRB(24, 17, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [TituloCampo(titulo), ?abaixo],
            ),
          ),
          Caneluras.faixa(cor: cores.pastelNoCampo),
        ],
      ),
    );
  }
}

/// Título de tela sobre o campo verde, lido como cabeçalho. Quebra entre
/// palavras e, com o texto ampliado, diminui para não partir nenhuma.
class TituloCampo extends StatelessWidget {
  const TituloCampo(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) {
    final estilo = Tipografia.titulo.copyWith(
      color: Cores.de(context).sobreCampo,
    );
    final escala = MediaQuery.textScalerOf(context);
    return Semantics(
      header: true,
      child: LayoutBuilder(
        builder: (context, limites) {
          final maior = _larguraDaMaiorPalavra(estilo, escala);
          final reducao = math.min(1.0, limites.maxWidth / maior);
          return Text(
            texto,
            style: estilo.copyWith(fontSize: estilo.fontSize! * reducao),
          );
        },
      ),
    );
  }

  double _larguraDaMaiorPalavra(TextStyle estilo, TextScaler escala) {
    final medidor = TextPainter(
      text: TextSpan(text: texto, style: estilo),
      textDirection: TextDirection.ltr,
      textScaler: escala,
    )..layout();
    final largura = medidor.minIntrinsicWidth;
    medidor.dispose();
    return largura;
  }
}

/// Primeira linha do campo em T5, T6 e T8: voltar e, em T5, a data.
class BarraVoltar extends StatelessWidget {
  const BarraVoltar({super.key, this.texto});

  final String? texto;

  @override
  Widget build(BuildContext context) {
    final cores = Cores.de(context);
    return Padding(
      padding: const EdgeInsets.only(left: 12, right: 24),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Voltar',
            constraints: const BoxConstraints.tightFor(width: 48, height: 48),
            onPressed: () => Navigator.of(context).maybePop(),
            icon: Semantics(
              // O Android precisa do nome também como rótulo, não só na dica.
              label: defaultTargetPlatform == TargetPlatform.android
                  ? 'Voltar'
                  : null,
              child: Icone(Icones.voltar, cor: cores.sobreCampo),
            ),
          ),
          if (texto case final texto?)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text(
                  texto,
                  style: Tipografia.meta.copyWith(color: cores.pastelNoCampo),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
