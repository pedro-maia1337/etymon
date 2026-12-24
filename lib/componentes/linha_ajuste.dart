import 'package:flutter/material.dart';

import '../design/cores.dart';
import '../design/desenhos.dart';
import '../design/tipografia.dart';
import 'icone.dart';

/// C10 Linha de ajuste: nome à esquerda, valor ou controle à direita.
class LinhaAjuste extends StatelessWidget {
  /// Mostra um valor; com [aoTocar], abre uma escolha.
  const LinhaAjuste.valor({
    super.key,
    required this.nome,
    required String this.valor,
    this.aoTocar,
  }) : ligada = null;

  /// Liga e desliga.
  const LinhaAjuste.chave({
    super.key,
    required this.nome,
    required bool this.ligada,
    required VoidCallback this.aoTocar,
  }) : valor = null;

  /// Leva a outro lugar.
  const LinhaAjuste.link({
    super.key,
    required this.nome,
    required VoidCallback this.aoTocar,
  }) : valor = null,
       ligada = null;

  final String nome;
  final String? valor;
  final bool? ligada;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    final cores = Cores.de(context);
    final textoNome = Text(
      nome,
      style: Tipografia.interface.copyWith(color: cores.texto),
    );
    final Widget conteudo;
    if (valor case final valor?) {
      // Com texto ampliado, o valor passa para a linha de baixo.
      conteudo = Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        children: [
          textoNome,
          Text(
            valor,
            style: Tipografia.interface.copyWith(color: cores.textoSuave),
          ),
        ],
      );
    } else {
      conteudo = Row(
        spacing: 16,
        children: [
          Expanded(child: textoNome),
          if (ligada case final ligada?)
            _Chave(ligada: ligada)
          else
            Icone(Icones.seta, cor: cores.verde),
        ],
      );
    }
    return MergeSemantics(
      child: Semantics(
        toggled: ligada,
        button: aoTocar != null && ligada == null ? true : null,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            highlightColor: cores.pastel,
            splashColor: Colors.transparent,
            onTap: aoTocar,
            child: Container(
              constraints: const BoxConstraints(minHeight: 60),
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: cores.linha)),
              ),
              child: Align(
                heightFactor: 1,
                child: SizedBox(width: double.infinity, child: conteudo),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Só o desenho: o toque e o rótulo são da linha inteira.
class _Chave extends StatelessWidget {
  const _Chave({required this.ligada});

  final bool ligada;

  @override
  Widget build(BuildContext context) {
    final cores = Cores.de(context);
    return SizedBox(
      width: 52,
      height: 32,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: ligada ? cores.verde : null,
          shape: StadiumBorder(
            side: ligada
                ? BorderSide.none
                : BorderSide(color: cores.controle, width: 1.5),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: AnimatedAlign(
            alignment: ligada ? Alignment.centerRight : Alignment.centerLeft,
            duration: Duration(
              milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 150,
            ),
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: ligada ? cores.sobreVerde : cores.controle,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
