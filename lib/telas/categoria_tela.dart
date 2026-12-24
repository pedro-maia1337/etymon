import 'package:flutter/material.dart';

import '../componentes/campo.dart';
import '../componentes/caneluras.dart';
import '../componentes/icone.dart';
import '../componentes/item_lista.dart';
import '../dados/conteudo.dart';
import '../dados/formatos.dart';
import '../design/cores.dart';
import '../design/desenhos.dart';
import '../design/tipografia.dart';
import '../estado/estado_app.dart';

/// T8 Palavras da categoria.
class CategoriaTela extends StatelessWidget {
  const CategoriaTela({super.key, required this.categoria});

  final Categoria categoria;

  @override
  Widget build(BuildContext context) {
    final palavras = Escopo.de(context).acervo.daCategoria(categoria);
    final areaSistema = MediaQuery.paddingOf(context);
    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: _CampoCategoria(categoria, palavras.length),
              ),
              SliverPadding(
                padding: EdgeInsets.only(bottom: areaSistema.bottom),
                sliver: SliverList.builder(
                  itemCount: palavras.length,
                  itemBuilder: (_, i) => ItemLista(palavra: palavras[i]),
                ),
              ),
            ],
          ),
          // Os ícones do sistema são claros: o verde continua atrás deles
          // quando o campo rola para fora.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: areaSistema.top,
            child: ColoredBox(color: Cores.de(context).campo),
          ),
        ],
      ),
    );
  }
}

class _CampoCategoria extends StatelessWidget {
  const _CampoCategoria(this.categoria, this.quantidade);

  final Categoria categoria;
  final int quantidade;

  @override
  Widget build(BuildContext context) {
    final pastel = Cores.de(context).pastelNoCampo;
    final deTema = categoria.tipo == TipoCategoria.tema;
    return Campo(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const BarraVoltar(),
          if (deTema)
            Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Caneluras.figura(
                figura: categoria.id,
                sulcos: 55,
                altura: 160,
                areaFigura: const Size(150, 124),
                cor: pastel,
              ),
            ),
          Padding(
            padding: deTema
                ? const EdgeInsets.fromLTRB(24, 20, 24, 24)
                : const EdgeInsets.fromLTRB(24, 13, 24, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!deTema) ...[
                  Icone(iconesOrigem[categoria.id]!, cor: pastel, tamanho: 40),
                  const SizedBox(height: 8),
                ],
                TituloCampo(categoria.nome, longo: categoria.nome.length > 9),
                const SizedBox(height: 12),
                Text(
                  quantidadePalavras(quantidade),
                  style: Tipografia.meta.copyWith(color: pastel),
                ),
              ],
            ),
          ),
          if (!deTema) Caneluras.faixa(cor: pastel),
        ],
      ),
    );
  }
}
