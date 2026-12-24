import 'package:flutter/material.dart';

import '../componentes/campo.dart';
import '../componentes/pagina_palavra.dart';
import '../dados/formatos.dart';
import '../dados/palavra.dart';
import '../estado/estado_app.dart';

/// T5 Detalhe da palavra.
class DetalheTela extends StatelessWidget {
  const DetalheTela({super.key, required this.palavra});

  final Palavra palavra;

  @override
  Widget build(BuildContext context) {
    final data = Escopo.de(context).acervo.dataDe(palavra);
    return Scaffold(
      body: PaginaPalavra(
        palavra: palavra,
        barra: BarraVoltar(texto: dataLonga(data)),
      ),
    );
  }
}
