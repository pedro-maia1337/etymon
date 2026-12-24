import 'package:flutter/material.dart';

import '../componentes/campo.dart';
import '../componentes/campo_busca.dart';
import '../componentes/estado_vazio.dart';
import '../componentes/icone.dart';
import '../componentes/item_lista.dart';
import '../dados/formatos.dart';
import '../design/cores.dart';
import '../design/desenhos.dart';
import '../design/tipografia.dart';
import '../estado/estado_app.dart';
import '../navegacao.dart';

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
    return MediaQuery.sizeOf(context).height >= 430 * escala;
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
        child: Row(
          spacing: 10,
          children: [
            Expanded(
              child: CampoBusca(controle: _busca, aoMudar: _aoMudarBusca),
            ),
            const _AoAcaso(),
          ],
        ),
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

/// Botão que abre uma palavra sorteada.
class _AoAcaso extends StatelessWidget {
  const _AoAcaso();

  @override
  Widget build(BuildContext context) {
    final cores = Cores.de(context);
    return IconButton(
      tooltip: 'Abrir ao acaso',
      constraints: const BoxConstraints.tightFor(width: 52, height: 52),
      style: IconButton.styleFrom(
        backgroundColor: cores.superficie,
        shape: const CircleBorder(),
      ),
      onPressed: () {
        FocusManager.instance.primaryFocus?.unfocus();
        abrirAcaso(context);
      },
      icon: Icone(Icones.livro, cor: cores.verde),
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
