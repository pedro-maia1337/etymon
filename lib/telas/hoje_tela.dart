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
class HojeTela extends StatefulWidget {
  const HojeTela({super.key});

  @override
  State<HojeTela> createState() => _HojeTelaState();
}

class _HojeTelaState extends State<HojeTela>
    with SingleTickerProviderStateMixin {
  late final _revelar = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
    value: 1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final estado = Escopo.de(context);
    final semMovimento = MediaQuery.disableAnimationsOf(context);
    final aVista =
        estado.aba == Aba.hoje && (ModalRoute.isCurrentOf(context) ?? true);
    if (!estado.faltaRevelar) return;
    // Com outra tela na frente, a letra espera lisa até T2 aparecer.
    _revelar.value = semMovimento ? 1 : 0;
    if (!aVista) return;
    estado.marcarRevelada();
    if (!semMovimento) _revelar.forward();
  }

  @override
  void dispose() {
    _revelar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final acervo = Escopo.de(context).acervo;
    final palavra = acervo.palavraDoDia;
    return PaginaPalavra(
      // Palavra nova, página nova: a leitura recomeça do topo.
      key: ValueKey(palavra.id),
      palavra: palavra,
      barra: _BarraHoje(data: dataLonga(acervo.dataDe(palavra))),
      revelar: _revelar,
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
