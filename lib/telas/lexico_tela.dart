import 'package:flutter/material.dart';

import '../componentes/campo.dart';
import '../componentes/campo_busca.dart';
import '../componentes/estado_vazio.dart';
import '../componentes/item_lista.dart';
import '../dados/formatos.dart';
import '../design/cores.dart';
import '../design/tipografia.dart';
import '../estado/estado_app.dart';

/// T3 Léxico.
class LexicoTela extends StatefulWidget {
  const LexicoTela({super.key});

  @override
  State<LexicoTela> createState() => _LexicoTelaState();
}

class _LexicoTelaState extends State<LexicoTela> {
  final _busca = TextEditingController();
  final _rolagem = ScrollController();

  @override
  void dispose() {
    _busca.dispose();
    _rolagem.dispose();
    super.dispose();
  }

  void _aoMudarBusca() {
    setState(() {});
    if (_rolagem.hasClients) _rolagem.jumpTo(0);
  }

  /// Com pouca altura para o tamanho do texto, o campo verde rola com a lista;
  /// fixo, ele não deixaria espaço para ela com o teclado aberto.
  bool _altoFixo(BuildContext context) {
    final escala = MediaQuery.textScalerOf(context).scale(16) / 16;
    return MediaQuery.sizeOf(context).height >= 400 * escala;
  }

  @override
  Widget build(BuildContext context) {
    final busca = _busca.text.trim();
    final palavras = Escopo.de(context).acervo.buscar(busca);
    final altoFixo = _altoFixo(context);

    final alto = CampoTitulo(
      titulo: 'Léxico',
      abaixo: Padding(
        padding: const EdgeInsets.only(top: 20),
        child: CampoBusca(controle: _busca, aoMudar: _aoMudarBusca),
      ),
    );
    final lista = CustomScrollView(
      controller: _rolagem,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      // Sem isto, o iOS mostraria o fundo da página acima do campo verde.
      physics: altoFixo ? null : const ClampingScrollPhysics(),
      slivers: [
        if (!altoFixo) SliverToBoxAdapter(child: alto),
        if (palavras.isEmpty)
          SliverToBoxAdapter(
            child: Semantics(
              liveRegion: true,
              child: EstadoVazio(
                titulo: 'Nada encontrado para "$busca"',
                orientacao: 'A busca inclui só as palavras já publicadas.',
              ),
            ),
          )
        else if (busca.isNotEmpty)
          SliverToBoxAdapter(child: _Quantidade(palavras.length)),
        SliverList.builder(
          itemCount: palavras.length,
          itemBuilder: (_, i) => ItemLista(palavra: palavras[i], busca: busca),
        ),
      ],
    );

    if (!altoFixo) return VerdeNoAlto(child: lista);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        alto,
        Expanded(child: lista),
      ],
    );
  }
}

class _Quantidade extends StatelessWidget {
  const _Quantidade(this.quantas);

  final int quantas;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
    child: Semantics(
      liveRegion: true,
      child: Text(
        quantidadePalavras(quantas),
        style: Tipografia.meta.copyWith(color: Cores.de(context).textoSuave),
      ),
    ),
  );
}
