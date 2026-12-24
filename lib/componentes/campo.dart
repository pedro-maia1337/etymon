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
            padding: EdgeInsets.fromLTRB(24, comVoltar ? 8 : 17, 24, 24),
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

/// Título de tela sobre o campo verde, lido como cabeçalho.
class TituloCampo extends StatelessWidget {
  const TituloCampo(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      texto,
      style: Tipografia.titulo.copyWith(color: Cores.de(context).sobreCampo),
    ),
  );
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
            icon: Icone(Icones.voltar, cor: cores.sobreCampo),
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
