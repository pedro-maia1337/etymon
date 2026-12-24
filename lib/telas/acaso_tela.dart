import 'dart:math';

import 'package:flutter/material.dart';

import '../componentes/campo.dart';
import '../componentes/caneluras.dart';
import '../componentes/pagina_palavra.dart';
import '../dados/palavra.dart';
import '../estado/estado_app.dart';

/// T5 aberta ao acaso (seção 3.8 da bíblia). "Outra" sorteia de novo.
class AcasoTela extends StatefulWidget {
  const AcasoTela({super.key, this.sorte});

  /// Só para os testes.
  final Random? sorte;

  @override
  State<AcasoTela> createState() => _AcasoTelaState();
}

class _AcasoTelaState extends State<AcasoTela>
    with SingleTickerProviderStateMixin {
  late final _sorte = widget.sorte ?? Random();
  late final _folhear = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  Palavra? _palavra;
  var _folhas = const <String>[];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_palavra == null) _sortear();
  }

  @override
  void dispose() {
    _folhear.dispose();
    super.dispose();
  }

  void _sortear() {
    final opcoes = [
      for (final p in Escopo.de(context).acervo.liberadas)
        if (p.id != _palavra?.id) p,
    ];
    final palavra = opcoes[_sorte.nextInt(opcoes.length)];
    final inicial = inicialInscrita(palavra.palavra);
    _palavra = palavra;
    _folhas = [
      ...['M', 'C', 'T', 'B'].where((l) => l != inicial).take(3),
      inicial,
    ];
    if (MediaQuery.disableAnimationsOf(context)) {
      _folhear.value = 1;
    } else {
      _folhear.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palavra = _palavra!;
    return Scaffold(
      body: PaginaPalavra(
        // Palavra nova, página nova: a leitura recomeça do topo.
        key: ValueKey(palavra.id),
        palavra: palavra,
        barra: const BarraVoltar(texto: 'Ao acaso'),
        revelar: _folhear,
        folhas: _folhas,
        aoSortear: () => setState(_sortear),
      ),
    );
  }
}
