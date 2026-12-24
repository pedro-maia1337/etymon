import 'package:flutter/material.dart';

import '../design/cores.dart';
import '../design/desenhos.dart';
import '../design/tipografia.dart';
import '../estado/estado_app.dart';
import 'caneluras.dart';
import 'icone.dart';

/// C1 Navegação.
class NavegacaoInferior extends StatelessWidget {
  const NavegacaoInferior({super.key});

  static const _itens = {
    Aba.hoje: ('Hoje', null),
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
                      // Hoje leva a inicial da palavra do dia, sempre em destaque.
                      ficha: aba == Aba.hoje
                          ? estado.acervo.palavraDoDia.palavra
                          : null,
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
    this.ficha,
  });

  final String nome;
  final String? icone;
  final bool ativo;
  final VoidCallback aoTocar;

  /// Palavra cuja inicial toma o lugar do ícone.
  final String? ficha;

  @override
  Widget build(BuildContext context) {
    final cores = Cores.de(context);
    final cor = ativo || ficha != null ? cores.verde : cores.textoSuave;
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
              if (ficha case final palavra?)
                _Ficha(palavra)
              else
                Icone(icone!, cor: cor),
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

/// Inicial da palavra do dia, em 52 × 32. Ocupa 24 de altura, como os ícones,
/// para os nomes ficarem alinhados.
class _Ficha extends StatelessWidget {
  const _Ficha(this.palavra);

  final String palavra;

  @override
  Widget build(BuildContext context) {
    final cores = Cores.de(context);
    return SizedBox(
      width: 52,
      height: 24,
      child: OverflowBox(
        maxHeight: 32,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: ColoredBox(
            color: cores.campo,
            child: Caneluras.letra(
              palavra: palavra,
              sulcos: 11,
              altura: 32,
              alturaLetra: 25,
              engrossado: .74,
              cor: cores.pastelNoCampo,
            ),
          ),
        ),
      ),
    );
  }
}
