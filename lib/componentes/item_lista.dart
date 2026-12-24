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
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: cores.linha)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _PalavraEData(
                    palavra: palavra.palavra,
                    data: dataCurta(Escopo.de(context).acervo.dataDe(palavra)),
                    busca: busca,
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
        ),
      ),
    );
  }
}

/// Na mesma linha de base. Se não couberem lado a lado, como acontece com
/// texto ampliado, a data desce.
class _PalavraEData extends StatelessWidget {
  const _PalavraEData({
    required this.palavra,
    required this.data,
    required this.busca,
  });

  static const _intervalo = 12.0;

  final String palavra;
  final String data;
  final String busca;

  @override
  Widget build(BuildContext context) {
    final cores = Cores.de(context);
    final textoPalavra = _Destacado(
      palavra,
      busca,
      Tipografia.item.copyWith(color: cores.texto),
    );
    final textoData = Text(
      data,
      style: Tipografia.meta.copyWith(color: cores.textoSuave),
    );
    final largura =
        _medir(context, palavra, Tipografia.item) +
        _intervalo +
        _medir(context, data, Tipografia.meta);
    return LayoutBuilder(
      builder: (context, limites) => largura <= limites.maxWidth
          ? Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Flexible(child: textoPalavra),
                textoData,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(fit: BoxFit.scaleDown, child: textoPalavra),
                textoData,
              ],
            ),
    );
  }

  static double _medir(BuildContext context, String texto, TextStyle estilo) =>
      TextPainter.computeWidth(
        text: TextSpan(text: texto, style: estilo),
        textDirection: TextDirection.ltr,
        textScaler: MediaQuery.textScalerOf(context),
      );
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
