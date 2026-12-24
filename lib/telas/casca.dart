import 'package:flutter/material.dart';

import '../componentes/navegacao_inferior.dart';
import '../estado/estado_app.dart';
import 'categorias_tela.dart';
import 'favoritos_tela.dart';
import 'hoje_tela.dart';
import 'lexico_tela.dart';

/// As quatro abas, com C1 fixa na base. Deslizar para os lados passa à aba
/// vizinha. Cada aba guarda sua posição.
class Casca extends StatefulWidget {
  const Casca({super.key});

  @override
  State<Casca> createState() => _CascaState();
}

class _CascaState extends State<Casca> {
  PageController? _paginas;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final aba = Escopo.de(context).aba.index;
    final paginas = _paginas ??= PageController(initialPage: aba);
    // O toque em C1 troca na hora; ao deslizar, a página já é a da aba.
    if (paginas.hasClients && paginas.page!.round() != aba) {
      paginas.jumpToPage(aba);
    }
  }

  @override
  void dispose() {
    _paginas?.dispose();
    super.dispose();
  }

  void _aoTrocar(int pagina) {
    // Fecha o teclado da busca.
    FocusManager.instance.primaryFocus?.unfocus();
    Escopo.de(context).irPara(Aba.values[pagina]);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    // As abas têm só o corpo: o Scaffold é este.
    body: PageView(
      controller: _paginas,
      onPageChanged: _aoTrocar,
      children: const [
        _AbaViva(HojeTela()),
        _AbaViva(LexicoTela()),
        _AbaViva(CategoriasTela()),
        _AbaViva(FavoritosTela()),
      ],
    ),
    bottomNavigationBar: const NavegacaoInferior(),
  );
}

/// Mantém a posição e a busca da aba enquanto outra está na tela.
class _AbaViva extends StatefulWidget {
  const _AbaViva(this.tela);

  final Widget tela;

  @override
  State<_AbaViva> createState() => _AbaVivaState();
}

class _AbaVivaState extends State<_AbaViva> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    // Sem isto, o leitor de tela junta o título e a busca em um item só.
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: widget.tela,
    );
  }
}
