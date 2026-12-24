import 'package:flutter/material.dart';

import '../componentes/bloco_tema.dart';
import '../componentes/campo.dart';
import '../componentes/linha_origem.dart';
import '../dados/acervo.dart';
import '../design/cores.dart';
import '../design/tipografia.dart';
import '../estado/estado_app.dart';

/// T7 Categorias.
class CategoriasTela extends StatelessWidget {
  const CategoriasTela({super.key});

  @override
  Widget build(BuildContext context) {
    final cores = Cores.de(context);
    final acervo = Escopo.de(context).acervo;
    return Column(
      children: [
        // Fica parado, para a barra de status estar sempre sobre o verde.
        const Campo(child: SizedBox(width: double.infinity)),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                // Acima disso, o título se parte no meio em 320 de largura.
                MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.3,
                  child: const CampoTitulo(titulo: 'Categorias'),
                ),
                _Rotulo('Tema', cor: cores.textoSuave, abaixo: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: _Grade(acervo),
                ),
                const SizedBox(height: 40),
                ColoredBox(
                  color: cores.campo,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Rotulo('Origem', cor: cores.pastelNoCampo, abaixo: 16),
                        for (final origem in acervo.origens)
                          LinhaOrigem(categoria: origem),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Rotulo extends StatelessWidget {
  const _Rotulo(this.texto, {required this.cor, required this.abaixo});

  final String texto;
  final Color cor;
  final double abaixo;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(24, 32, 24, abaixo),
    child: Semantics(
      header: true,
      child: Text(texto, style: Tipografia.meta.copyWith(color: cor)),
    ),
  );
}

/// O primeiro tema na largura toda e os outros em duas colunas.
class _Grade extends StatelessWidget {
  const _Grade(this.acervo);

  final Acervo acervo;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, limites) {
      final coluna = (limites.maxWidth - BlocoTema.intervalo) / 2;
      final temas = acervo.temas;
      BlocoTema bloco(int i) => BlocoTema(
        categoria: temas[i],
        quantidade: acervo.daCategoria(temas[i]).length,
        tom: TomBloco.daPosicao(acervo.conteudo.temas.indexOf(temas[i])),
        coluna: coluna,
        largo: i == 0,
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: BlocoTema.intervalo,
        children: [
          bloco(0),
          for (var i = 1; i < temas.length; i += 2)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: BlocoTema.intervalo,
                children: [
                  Expanded(child: bloco(i)),
                  Expanded(
                    child: i + 1 < temas.length
                        ? bloco(i + 1)
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
        ],
      );
    },
  );
}
