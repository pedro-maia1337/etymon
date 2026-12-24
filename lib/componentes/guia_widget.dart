import 'package:flutter/material.dart';

import '../design/cores.dart';
import '../design/tipografia.dart';
import '../nome.dart';
import 'folha.dart';

const _passosAndroid = [
  'Toque e segure um espaço vazio da tela inicial.',
  'Toque em Widgets e procure $nomeDoApp.',
  'Arraste o widget para a tela.',
];

const _passosIos = [
  'Toque e segure um espaço vazio da tela inicial.',
  'Toque em Editar e em Adicionar Widget.',
  'Procure $nomeDoApp e escolha o tamanho.',
];

/// C9 Guia do widget. Termina quando a folha fecha.
Future<void> abrirGuiaWidget(BuildContext context) => mostrarFolha<void>(
  context,
  titulo: 'Como adicionar o widget',
  conteudo: (context) {
    final passos = Theme.of(context).platform == TargetPlatform.iOS
        ? _passosIos
        : _passosAndroid;
    return Column(
      children: [
        for (final (i, texto) in passos.indexed)
          _Passo(numero: i + 1, texto: texto),
      ],
    );
  },
);

class _Passo extends StatelessWidget {
  const _Passo({required this.numero, required this.texto});

  final int numero;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final cores = Cores.de(context);
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: cores.linha)),
        ),
        child: Row(
          spacing: 16,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 32),
              child: Text(
                '$numero',
                style: Tipografia.abertura.copyWith(
                  height: 1,
                  color: cores.verde,
                ),
              ),
            ),
            Expanded(
              child: Text(
                texto,
                semanticsLabel: texto.replaceAll(nomeDoApp, nomeFalado),
                style: Tipografia.interface.copyWith(color: cores.texto),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
