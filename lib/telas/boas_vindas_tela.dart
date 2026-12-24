import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../componentes/guia_widget.dart';
import '../componentes/widget_pequeno.dart';
import '../dados/palavra.dart';
import '../design/cores.dart';
import '../design/tipografia.dart';
import '../estado/estado_app.dart';
import '../nome.dart';
import '../servicos/widget_inicial.dart';

/// T1 Boas-vindas.
class BoasVindasTela extends StatelessWidget {
  const BoasVindasTela({super.key});

  @override
  Widget build(BuildContext context) {
    final cores = Cores.de(context);
    final estado = Escopo.de(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: cores.campo,
        body: SafeArea(
          // Com texto ampliado ou tela baixa, o conteúdo rola.
          child: LayoutBuilder(
            builder: (context, limites) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: limites.maxHeight),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 48, 24, 8),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Apresentacao(cores: cores),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: _PreviaWidget(
                          palavra: estado.acervo.palavraDoDia,
                        ),
                      ),
                      _Acoes(
                        cores: cores,
                        aoAdicionarWidget: () async {
                          if (!await pedirWidget() && context.mounted) {
                            await abrirGuiaWidget(context);
                          }
                          estado.concluirBoasVindas();
                        },
                        aoPular: estado.concluirBoasVindas,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Apresentacao extends StatelessWidget {
  const _Apresentacao({required this.cores});

  final Cores cores;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(
        header: true,
        // Com texto ampliado, o nome diminui para caber em uma linha.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            nomeDesenhado,
            semanticsLabel: nomeDoApp,
            style: Tipografia.abertura.copyWith(color: cores.sobreCampo),
          ),
        ),
      ),
      const SizedBox(height: 12),
      Text(
        'Uma palavra por dia, e a história que ela carrega.',
        style: Tipografia.fraseBoasVindas.copyWith(color: cores.pastelNoCampo),
      ),
    ],
  );
}

/// C11 em uma tela inicial de celular simplificada.
class _PreviaWidget extends StatelessWidget {
  const _PreviaWidget({required this.palavra});

  final Palavra palavra;

  @override
  Widget build(BuildContext context) {
    final cores = Cores.de(context);
    final icone = Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        color: cores.quadroIcone,
        borderRadius: BorderRadius.circular(16),
      ),
    );
    final linha = Row(spacing: 16, children: [icone, icone]);
    return Container(
      height: 262,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cores.quadroWidget,
        borderRadius: BorderRadius.circular(16),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          spacing: 20,
          children: [
            WidgetPequeno(palavra: palavra),
            Column(spacing: 24, children: [linha, linha]),
          ],
        ),
      ),
    );
  }
}

class _Acoes extends StatelessWidget {
  const _Acoes({
    required this.cores,
    required this.aoAdicionarWidget,
    required this.aoPular,
  });

  final Cores cores;
  final VoidCallback aoAdicionarWidget;
  final VoidCallback aoPular;

  @override
  Widget build(BuildContext context) {
    ButtonStyle estilo(Color texto, [Color? fundo]) => TextButton.styleFrom(
      minimumSize: const Size.fromHeight(52),
      shape: const StadiumBorder(),
      textStyle: Tipografia.botao,
      foregroundColor: texto,
      backgroundColor: fundo,
    );
    return Column(
      spacing: 4,
      children: [
        TextButton(
          style: estilo(cores.sobreBotaoNoCampo, cores.botaoNoCampo),
          onPressed: aoAdicionarWidget,
          child: const Text('Adicionar widget'),
        ),
        TextButton(
          style: estilo(cores.sobreCampo),
          onPressed: aoPular,
          child: const Text('Agora não'),
        ),
      ],
    );
  }
}
