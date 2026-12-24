import 'package:flutter/material.dart';

import '../componentes/icone.dart';
import '../componentes/pagina_palavra.dart';
import '../dados/formatos.dart';
import '../design/cores.dart';
import '../design/desenhos.dart';
import '../design/tipografia.dart';
import '../estado/estado_app.dart';
import '../navegacao.dart';

/// T2 Hoje.
class HojeTela extends StatelessWidget {
  const HojeTela({super.key});

  @override
  Widget build(BuildContext context) {
    final acervo = Escopo.de(context).acervo;
    final palavra = acervo.palavraDoDia;
    return PaginaPalavra(
      // Palavra nova, página nova: a leitura recomeça do topo.
      key: ValueKey(palavra.id),
      palavra: palavra,
      barra: _BarraHoje(data: dataLonga(acervo.dataDe(palavra))),
    );
  }
}

/// Data e C2, o botão de ajustes.
class _BarraHoje extends StatelessWidget {
  const _BarraHoje({required this.data});

  final String data;

  @override
  Widget build(BuildContext context) {
    final cores = Cores.de(context);
    return Padding(
      padding: const EdgeInsets.only(left: 24, right: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              data,
              style: Tipografia.meta.copyWith(color: cores.pastelNoCampo),
            ),
          ),
          IconButton(
            tooltip: 'Ajustes',
            constraints: const BoxConstraints.tightFor(width: 48, height: 48),
            onPressed: () => abrirAjustes(context),
            icon: Icone(Icones.ajustes, cor: cores.sobreCampo),
          ),
        ],
      ),
    );
  }
}
