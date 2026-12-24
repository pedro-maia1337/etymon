import 'package:flutter/material.dart';

import '../dados/palavra.dart';
import '../design/cores.dart';
import '../design/tipografia.dart';
import 'caneluras.dart';

/// C11 desenhado dentro do app, para a prévia de T1. O da tela inicial do
/// celular é nativo. O texto não cresce com o ajuste do sistema: é uma prévia
/// em tamanho real.
class WidgetPequeno extends StatelessWidget {
  const WidgetPequeno({super.key, required this.palavra});

  final Palavra palavra;

  @override
  Widget build(BuildContext context) {
    final cores = Cores.de(context);
    return MediaQuery.withNoTextScaling(
      child: Container(
        width: 158,
        height: 158,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: cores.campo,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Caneluras.letra(
              palavra: palavra.palavra,
              sulcos: 33,
              altura: 54,
              alturaLetra: 38,
              cor: cores.pastelNoCampo,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    palavra.palavra,
                    maxLines: 1,
                    style: Tipografia.palavraWidgetPequeno.copyWith(
                      color: cores.sobreCampo,
                    ),
                  ),
                  Text(
                    palavra.resumo,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: Tipografia.resumoWidgetPequeno.copyWith(
                      color: cores.pastelNoCampo,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
