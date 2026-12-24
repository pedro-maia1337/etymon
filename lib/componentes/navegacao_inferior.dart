import 'package:flutter/material.dart';

import '../design/cores.dart';
import '../design/desenhos.dart';
import '../design/tipografia.dart';
import '../estado/estado_app.dart';
import 'icone.dart';

/// C1 Navegação.
class NavegacaoInferior extends StatelessWidget {
  const NavegacaoInferior({super.key});

  static const _itens = {
    Aba.hoje: ('Hoje', Icones.hoje),
    Aba.lexico: ('Léxico', Icones.lexico),
    Aba.categorias: ('Categorias', Icones.categorias),
    Aba.favoritos: ('Favoritos', Icones.favoritos),
  };

  @override
  Widget build(BuildContext context) {
    final cores = Cores.de(context);
    final estado = Escopo.de(context);
    return Material(
      color: cores.fundo,
      shape: Border(top: BorderSide(color: cores.linha)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
          // Quatro nomes lado a lado: o texto cresce até onde cabe.
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.3,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final MapEntry(key: aba, value: (nome, icone))
                    in _itens.entries)
                  Expanded(
                    child: _Item(
                      nome: nome,
                      icone: icone,
                      ativo: estado.aba == aba,
                      aoTocar: () => estado.irPara(aba),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.nome,
    required this.icone,
    required this.ativo,
    required this.aoTocar,
  });

  final String nome;
  final String icone;
  final bool ativo;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final cores = Cores.de(context);
    final cor = ativo ? cores.verde : cores.textoSuave;
    return Semantics(
      button: true,
      selected: ativo,
      child: InkResponse(
        onTap: aoTocar,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              const SizedBox.shrink(),
              Icone(icone, cor: cor),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  nome,
                  maxLines: 1,
                  style: Tipografia.aba.copyWith(color: cor),
                ),
              ),
              if (ativo) Interponto(cor: cor, tamanho: 6),
            ],
          ),
        ),
      ),
    );
  }
}
