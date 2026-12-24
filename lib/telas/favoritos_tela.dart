import 'package:flutter/material.dart';

import '../componentes/campo.dart';
import '../componentes/caneluras.dart';
import '../componentes/estado_vazio.dart';
import '../componentes/item_lista.dart';
import '../design/cores.dart';
import '../estado/estado_app.dart';

/// T4 Favoritos.
class FavoritosTela extends StatelessWidget {
  const FavoritosTela({super.key});

  @override
  Widget build(BuildContext context) {
    final favoritas = Escopo.de(context).favoritas;
    if (favoritas.isEmpty) return const _SemFavoritos();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CampoTitulo(titulo: 'Favoritos'),
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.zero,
            itemCount: favoritas.length,
            itemBuilder: (_, i) => ItemLista(palavra: favoritas[i]),
          ),
        ),
      ],
    );
  }
}

class _SemFavoritos extends StatelessWidget {
  const _SemFavoritos();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      // Mantém o verde sob a barra de status quando o conteúdo rola.
      const Campo(child: SizedBox.shrink()),
      Expanded(
        child: MediaQuery.removePadding(
          context: context,
          removeTop: true,
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Campo(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Padding(
                        padding: EdgeInsets.fromLTRB(24, 17, 24, 24),
                        child: TituloCampo('Favoritos'),
                      ),
                      Caneluras.figura(
                        figura: 'marcador',
                        sulcos: 55,
                        altura: 264,
                        areaFigura: const Size(150, 168),
                        cor: Cores.de(context).pastelNoCampo,
                      ),
                    ],
                  ),
                ),
                const EstadoVazio(
                  titulo: 'Nenhuma palavra guardada',
                  orientacao:
                      'Toque em Favoritar em uma palavra para encontrá-la '
                      'aqui.',
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}
