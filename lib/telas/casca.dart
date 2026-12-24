import 'package:flutter/material.dart';

import '../componentes/navegacao_inferior.dart';
import '../estado/estado_app.dart';
import 'categorias_tela.dart';
import 'favoritos_tela.dart';
import 'hoje_tela.dart';
import 'lexico_tela.dart';

/// As quatro abas, com C1 fixa na base. Cada aba guarda sua posição.
class Casca extends StatelessWidget {
  const Casca({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    // As abas têm só o corpo: o Scaffold é este.
    body: IndexedStack(
      index: Escopo.de(context).aba.index,
      children: const [
        HojeTela(),
        LexicoTela(),
        CategoriasTela(),
        FavoritosTela(),
      ],
    ),
    bottomNavigationBar: const NavegacaoInferior(),
  );
}
