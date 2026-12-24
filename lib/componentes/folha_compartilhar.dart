import 'package:flutter/material.dart';

import '../dados/palavra.dart';
import '../design/cores.dart';
import '../design/tipografia.dart';
import '../servicos/compartilhar.dart';
import 'cartao.dart';
import 'folha.dart';

/// C15 Folha de compartilhar: imagem, em dois formatos, ou só o texto.
Future<void> abrirCompartilhar(BuildContext context, Palavra palavra) =>
    mostrarFolha<void>(
      context,
      titulo: 'Compartilhar',
      conteudo: (_) => _Conteudo(palavra),
    );

class _Conteudo extends StatefulWidget {
  const _Conteudo(this.palavra);

  final Palavra palavra;

  @override
  State<_Conteudo> createState() => _ConteudoState();
}

class _ConteudoState extends State<_Conteudo> {
  var _formato = FormatoCartao.vertical;
  var _enviando = false;

  /// A folha fecha antes de o menu do sistema aparecer.
  Future<void> _enviar(Future<void> Function() abrirMenu) async {
    if (_enviando) return;
    setState(() => _enviando = true);
    try {
      await abrirMenu();
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  Future<void> _imagem() async {
    final navegador = Navigator.of(context);
    final png = await gerarCartao(widget.palavra, _formato);
    if (!mounted) return;
    navegador.pop();
    await compartilharImagem(widget.palavra, png);
  }

  Future<void> _texto() {
    Navigator.of(context).pop();
    return compartilhar(widget.palavra);
  }

  @override
  Widget build(BuildContext context) {
    final cores = Cores.de(context);
    final altura = _formato == FormatoCartao.vertical ? 348.0 : 300.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // A mesma altura nos dois formatos: os botões não saem do lugar.
        SizedBox(
          height: 348,
          child: Center(
            child: Semantics(
              image: true,
              label: 'Prévia da imagem com ${widget.palavra.palavra}',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  height: altura,
                  child: AspectRatio(
                    aspectRatio: FormatoCartao.largura / _formato.altura,
                    child: CustomPaint(
                      painter: CartaoPainter(widget.palavra, _formato),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        _EscolhaFormato(
          atual: _formato,
          aoEscolher: (f) => setState(() => _formato = f),
        ),
        const SizedBox(height: 16),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(48, 52),
            backgroundColor: cores.texto,
            foregroundColor: cores.sobreVerde,
            textStyle: Tipografia.botao,
            shape: const StadiumBorder(),
          ),
          onPressed: () => _enviar(_imagem),
          child: const Text('Compartilhar imagem', textAlign: TextAlign.center),
        ),
        const SizedBox(height: 4),
        TextButton(
          style: TextButton.styleFrom(
            minimumSize: const Size(48, 48),
            foregroundColor: cores.verde,
            textStyle: Tipografia.botao,
            shape: const StadiumBorder(),
          ),
          onPressed: () => _enviar(_texto),
          child: const Text('Só o texto'),
        ),
      ],
    );
  }
}

/// "Vertical" ou "Quadrado", em uma cápsula com contorno.
class _EscolhaFormato extends StatelessWidget {
  const _EscolhaFormato({required this.atual, required this.aoEscolher});

  final FormatoCartao atual;
  final ValueChanged<FormatoCartao> aoEscolher;

  @override
  Widget build(BuildContext context) {
    final cores = Cores.de(context);
    return Container(
      decoration: ShapeDecoration(
        shape: StadiumBorder(
          side: BorderSide(color: cores.controle, width: 1.5),
        ),
      ),
      child: Row(
        children: [
          for (final f in FormatoCartao.values)
            Expanded(
              child: Semantics(
                button: true,
                inMutuallyExclusiveGroup: true,
                checked: f == atual,
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: () => aoEscolher(f),
                  child: Container(
                    // O toque ocupa os 52 da cápsula; a marca, 44.
                    constraints: const BoxConstraints(minHeight: 52),
                    padding: const EdgeInsets.all(4),
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        shape: const StadiumBorder(),
                        color: f == atual ? cores.verde : null,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 10,
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            f.nome,
                            style: Tipografia.botao.copyWith(
                              color: f == atual
                                  ? cores.sobreVerde
                                  : cores.texto,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
