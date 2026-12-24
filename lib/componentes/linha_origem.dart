import 'package:flutter/material.dart';

import '../dados/conteudo.dart';
import '../dados/formatos.dart';
import '../design/cores.dart';
import '../design/desenhos.dart';
import '../design/tipografia.dart';
import '../navegacao.dart';
import 'icone.dart';

/// C13 Item de categoria, de origem, sobre o campo verde. O toque abre T8, ou
/// chama [aoTocar] em T10, onde também aparece a quantidade.
class LinhaOrigem extends StatelessWidget {
  const LinhaOrigem({
    super.key,
    required this.categoria,
    this.quantidade,
    this.aoTocar,
  });

  final Categoria categoria;
  final int? quantidade;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    final cores = Cores.de(context);
    return Semantics(
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          highlightColor: cores.pastelNoCampo.withValues(alpha: .24),
          splashColor: Colors.transparent,
          onTap: aoTocar ?? () => abrirCategoria(context, categoria),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            padding: const EdgeInsets.only(top: 11, bottom: 12),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: cores.pastelNoCampo.withValues(alpha: .24),
                ),
              ),
            ),
            child: Row(
              spacing: 16,
              children: [
                Icone(iconesOrigem[categoria.id]!, cor: cores.pastelNoCampo),
                Expanded(
                  child: Text(
                    categoria.nome,
                    style: Tipografia.item.copyWith(
                      fontSize: 26,
                      height: 32 / 26,
                      color: cores.sobreCampo,
                    ),
                  ),
                ),
                if (quantidade case final quantas?)
                  Text(
                    '$quantas',
                    semanticsLabel: quantidadePalavras(quantas),
                    style: Tipografia.meta.copyWith(color: cores.pastelNoCampo),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
