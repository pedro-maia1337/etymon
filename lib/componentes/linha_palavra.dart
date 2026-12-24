import 'package:flutter/material.dart';

import '../dados/palavra.dart';
import '../design/cores.dart';
import '../design/desenhos.dart';
import '../design/tipografia.dart';
import '../navegacao.dart';
import 'icone.dart';

/// C14 Palavra ligada: palavra, resumo e seta. O toque abre T5.
class LinhaPalavra extends StatelessWidget {
  const LinhaPalavra(this.palavra, {super.key});

  final Palavra palavra;

  @override
  Widget build(BuildContext context) {
    final cores = Cores.de(context);
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            highlightColor: cores.pastel,
            splashColor: Colors.transparent,
            onTap: () => abrirDetalhe(context, palavra),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: cores.linha)),
              ),
              child: Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            palavra.palavra,
                            style: Tipografia.item.copyWith(color: cores.texto),
                          ),
                        ),
                        Text(
                          palavra.resumo,
                          style: Tipografia.resumoLista.copyWith(
                            color: cores.textoSuave,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icone(Icones.seta, cor: cores.verde),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
