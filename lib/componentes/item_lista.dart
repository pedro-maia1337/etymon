import 'package:flutter/material.dart';

import '../dados/formatos.dart';
import '../dados/palavra.dart';
import '../dados/texto.dart';
import '../design/cores.dart';
import '../design/tipografia.dart';
import '../estado/estado_app.dart';
import '../navegacao.dart';

/// C6 Item de lista. O toque abre T5.
class ItemLista extends StatelessWidget {
  const ItemLista({super.key, required this.palavra, this.busca = ''});

  final Palavra palavra;

  /// Trecho a destacar na palavra e no resumo.
  final String busca;

  @override
  Widget build(BuildContext context) {
    final cores = Cores.de(context);
    final data = dataCurta(Escopo.de(context).acervo.dataDe(palavra));
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        highlightColor: cores.pastel,
        splashColor: Colors.transparent,
        onTap: () => abrirDetalhe(context, palavra),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 24),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: cores.linha)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Com texto ampliado, a data passa para a linha de baixo.
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                children: [
                  _Destacado(
                    palavra.palavra,
                    busca,
                    Tipografia.item.copyWith(color: cores.texto),
                  ),
                  Text(
                    data,
                    style: Tipografia.meta.copyWith(color: cores.textoSuave),
                  ),
                ],
              ),
              _Destacado(
                palavra.resumo,
                busca,
                Tipografia.resumoLista.copyWith(color: cores.textoSuave),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Destacado extends StatelessWidget {
  const _Destacado(this.texto, this.busca, this.estilo);

  final String texto;
  final String busca;
  final TextStyle estilo;

  @override
  Widget build(BuildContext context) {
    final trecho = encontrarTrecho(texto, busca);
    if (trecho == null) return Text(texto, style: estilo);
    final verde = Cores.de(context).verde;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: texto.substring(0, trecho.inicio)),
          TextSpan(
            text: texto.substring(trecho.inicio, trecho.fim),
            style: TextStyle(
              color: verde,
              decoration: TextDecoration.underline,
              decorationColor: verde,
            ),
          ),
          TextSpan(text: texto.substring(trecho.fim)),
        ],
      ),
      style: estilo,
    );
  }
}
