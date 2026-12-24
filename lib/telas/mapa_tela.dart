import 'package:flutter/material.dart';

import '../componentes/campo.dart';
import '../componentes/linha_origem.dart';
import '../componentes/linha_palavra.dart';
import '../componentes/mapa_origens.dart';
import '../dados/conteudo.dart';
import '../dados/formatos.dart';
import '../design/cores.dart';
import '../design/tipografia.dart';
import '../estado/estado_app.dart';
import '../navegacao.dart';

/// T10 Mapa das origens. Escolher uma aproxima o mapa; voltar desfaz.
class MapaTela extends StatefulWidget {
  const MapaTela({super.key});

  @override
  State<MapaTela> createState() => _MapaTelaState();
}

class _MapaTelaState extends State<MapaTela> {
  final _rolagem = ScrollController();
  Categoria? _escolhida;

  @override
  void dispose() {
    _rolagem.dispose();
    super.dispose();
  }

  void _escolher(Categoria? origem) {
    setState(() => _escolhida = origem);
    if (_rolagem.hasClients) _rolagem.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final cores = Cores.de(context);
    final acervo = Escopo.de(context).acervo;
    final escolhida = _escolhida;
    return PopScope(
      canPop: escolhida == null,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) _escolher(null);
      },
      child: Scaffold(
        backgroundColor: escolhida == null ? cores.campo : null,
        body: VerdeNoAlto(
          child: SingleChildScrollView(
            controller: _rolagem,
            // Sem isto, o iOS mostraria o fundo da página acima do verde.
            physics: const ClampingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Campo(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      BarraVoltar(
                        texto: escolhida == null
                            ? 'Categorias'
                            : quantidadePalavras(
                                acervo.daCategoria(escolhida).length,
                              ),
                      ),
                      Container(
                        // O mapa não muda de lugar com um nome de duas linhas.
                        constraints: const BoxConstraints(minHeight: 88),
                        alignment: AlignmentDirectional.bottomStart,
                        margin: const EdgeInsets.fromLTRB(24, 5, 16, 12),
                        child: TituloCampo(
                          escolhida?.nome ?? 'Origens',
                          longo: (escolhida?.nome.length ?? 0) > 9,
                          menor: (escolhida?.nome.length ?? 0) > 18,
                        ),
                      ),
                      MapaOrigens(
                        quantidades: {
                          for (final o in acervo.origens)
                            o.id: acervo.daCategoria(o).length,
                        },
                        altura: 280,
                        escolhida: escolhida?.id,
                        aoTocar: escolhida != null
                            ? null
                            : (id) {
                                for (final o in acervo.origens) {
                                  if (o.id == id) _escolher(o);
                                }
                              },
                      ),
                    ],
                  ),
                ),
                if (escolhida == null)
                  for (final origem in acervo.origens)
                    LinhaOrigem(
                      categoria: origem,
                      quantidade: acervo.daCategoria(origem).length,
                      aoTocar: () => _escolher(origem),
                    )
                else
                  _Amostra(escolhida),
                SizedBox(height: MediaQuery.paddingOf(context).bottom + 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// As três palavras mais recentes da origem e a passagem para T8.
class _Amostra extends StatelessWidget {
  const _Amostra(this.origem);

  final Categoria origem;

  @override
  Widget build(BuildContext context) {
    final cores = Cores.de(context);
    final palavras = Escopo.de(context).acervo.daCategoria(origem);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final p in palavras.take(3)) LinhaPalavra(p),
          const SizedBox(height: 20),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(48, 52),
              backgroundColor: cores.texto,
              foregroundColor: cores.sobreVerde,
              textStyle: Tipografia.botao,
              shape: const StadiumBorder(),
            ),
            onPressed: () => abrirCategoria(context, origem),
            child: Text(
              palavras.length == 1
                  ? 'Ver a palavra'
                  : 'Ver as ${quantidadePalavras(palavras.length)}',
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
